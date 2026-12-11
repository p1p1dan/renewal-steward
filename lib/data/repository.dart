import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/card_mask.dart';
import '../core/clock.dart';
import '../core/dates.dart';
import '../core/enums.dart';
import '../core/expiry.dart';
import '../core/lww.dart';
import '../core/mailboxes.dart';
import '../core/members.dart';
import '../core/seats.dart';
import 'app_database.dart';

class InventorySnapshot {
  const InventorySnapshot({
    required this.cards,
    required this.ips,
    required this.servers,
    required this.apps,
    required this.domains,
    required this.teams,
    required this.subscriptions,
    required this.ledger,
    this.categories = const [],
  });

  final List<CreditCard> cards;
  final List<StaticIp> ips;
  final List<Server> servers;
  final List<DeployedApp> apps;
  final List<Domain> domains;
  final List<ClaudeTeam> teams;
  final List<Subscription> subscriptions;
  final List<LedgerEntry> ledger;
  final List<LedgerCategory> categories;

  List<ClaudeTeam> get managedTeams =>
      [for (final e in teams) if (!e.isJoinedSeat) e];

  List<ClaudeTeam> get joinedSeats =>
      [for (final e in teams) if (e.isJoinedSeat) e];

  /// 子号卡片。同一邮箱只出现一次，席位归属仍是管理员记录上的 seatEmails。
  List<TeamMember> get members => collectTeamMembers(
        teams: teams,
        domains: domains,
        subscriptions: subscriptions,
        ips: ips,
      );

  CreditCard? cardById(int? id) {
    if (id == null) return null;
    for (final e in cards) {
      if (e.id == id) return e;
    }
    return null;
  }

  StaticIp? ipById(int? id) {
    if (id == null) return null;
    for (final e in ips) {
      if (e.id == id) return e;
    }
    return null;
  }

  Server? serverById(int? id) {
    if (id == null) return null;
    for (final e in servers) {
      if (e.id == id) return e;
    }
    return null;
  }

  Domain? domainById(int? id) {
    if (id == null) return null;
    for (final e in domains) {
      if (e.id == id) return e;
    }
    return null;
  }

  ClaudeTeam? teamById(int? id) {
    if (id == null) return null;
    for (final e in teams) {
      if (e.id == id) return e;
    }
    return null;
  }

  DeployedApp? appById(int? id) {
    if (id == null) return null;
    for (final e in apps) {
      if (e.id == id) return e;
    }
    return null;
  }

  Subscription? subscriptionById(int? id) {
    if (id == null) return null;
    for (final e in subscriptions) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<DeployedApp> appsForServer(int serverId) =>
      apps.where((a) => a.serverId == serverId).toList();

  List<StaticIp> ipsForServer(int serverId) =>
      ips.where((i) => i.serverId == serverId).toList();

  String labelOf(ResourceType type, int id) {
    switch (type) {
      case ResourceType.creditCard:
        final c = cardById(id);
        return c == null ? '信用卡 #$id' : '${c.nickname}（尾号 ${c.lastFour}）';
      case ResourceType.domain:
        return domainById(id)?.name ?? '域名 #$id';
      case ResourceType.staticIp:
        return ipById(id)?.address ?? '静态 IP #$id';
      case ResourceType.server:
        return serverById(id)?.name ?? '服务器 #$id';
      case ResourceType.deployedApp:
        return appById(id)?.name ?? '应用 #$id';
      case ResourceType.claudeTeam:
        final team = teamById(id);
        if (team == null) return '团队 #$id';
        if (team.isJoinedSeat) {
          final name = team.workspaceName.trim().isNotEmpty
              ? team.workspaceName.trim()
              : team.account;
          return '成员 $name';
        }
        return team.account;
      case ResourceType.subscription:
        return subscriptionById(id)?.name ?? '订阅 #$id';
    }
  }
}

class StewardRepository {
  StewardRepository(this.db);

  final AppDatabase db;

  String _newGuid(String? guid) {
    final g = guid?.trim() ?? '';
    return g.isEmpty ? const Uuid().v4() : g;
  }

  Future<void> recordTombstone(String guid, String entityType, {DateTime? deletedAt}) async {
    final when = deletedAt ?? utcNow();
    await db.into(db.syncTombstones).insertOnConflictUpdate(
      SyncTombstonesCompanion.insert(
        guid: guid,
        entityType: entityType,
        deletedAt: when,
      ),
    );
  }

  Future<void> _deleteByIdWithTombstone({
    required String entityType,
    required String table,
    required int id,
    String guidColumn = 'guid',
  }) async {
    final rows = await db.customSelect(
      'SELECT $guidColumn AS g FROM $table WHERE id = ?',
      variables: [Variable<int>(id)],
    ).get();
    if (table == 'servers') {
      final apps = await (db.select(db.deployedApps)..where((t) => t.serverId.equals(id))).get();
      for (final a in apps) {
        await recordTombstone(a.guid, SyncEntityType.deployedApp);
      }
    }
    await db.customStatement('DELETE FROM $table WHERE id = ?', [id]);
    if (rows.isNotEmpty) {
      final g = rows.first.read<String>('g');
      if (g.isNotEmpty) await recordTombstone(g, entityType);
    }
  }

  Future<InventorySnapshot> fetchSnapshot() async {
    return InventorySnapshot(
      cards: await db.select(db.creditCards).get(),
      ips: await db.select(db.staticIps).get(),
      servers: await db.select(db.servers).get(),
      apps: await db.select(db.deployedApps).get(),
      domains: await db.select(db.domains).get(),
      teams: await db.select(db.claudeTeams).get(),
      subscriptions: await db.select(db.subscriptions).get(),
      ledger: await (db.select(db.ledgerEntries)
            ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
          .get(),
      categories: await (db.select(db.ledgerCategoriesTable)
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.id)]))
          .get(),
    );
  }

  Stream<InventorySnapshot> watchSnapshot() async* {
    yield await fetchSnapshot();
    await for (final _ in db.tableUpdates(TableUpdateQuery.any())) {
      yield await fetchSnapshot();
    }
  }

  // ---------- credit cards ----------

  Future<int> addCreditCard({
    required String nickname,
    String? fullNumber,
    String? lastFour,
    CardBrand? brand,
    int? expiryMonth,
    int? expiryYear,
    String notes = '',
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    final digits = digitsOnly(fullNumber);
    final four = (lastFour != null && lastFour.isNotEmpty)
        ? lastFour
        : lastFourOf(digits);
    final resolvedBrand = brand ??
        (digits.isEmpty ? CardBrand.other : CardBrand.detect(digits));
    return db
        .into(db.creditCards)
        .insert(
          CreditCardsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            nickname: nickname.trim(),
            lastFour: four,
            fullNumber: Value(digits.isEmpty ? null : digits),
            brand: resolvedBrand.name,
            expiryMonth: Value(expiryMonth),
            expiryYear: Value(expiryYear),
            notes: Value(notes.trim()),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateCreditCard({
    required int id,
    required String nickname,
    String? fullNumber,
    String? lastFour,
    CardBrand? brand,
    int? expiryMonth,
    int? expiryYear,
    String notes = '',
    DateTime? updatedAt,
  }) async {
    final digits = digitsOnly(fullNumber);
    final four = (lastFour != null && lastFour.isNotEmpty)
        ? lastFour
        : lastFourOf(digits);
    final resolvedBrand = brand ??
        (digits.isEmpty ? CardBrand.other : CardBrand.detect(digits));
    await (db.update(db.creditCards)..where((t) => t.id.equals(id))).write(
      CreditCardsCompanion(
        nickname: Value(nickname.trim()),
        lastFour: Value(four),
        fullNumber: Value(digits.isEmpty ? null : digits),
        brand: Value(resolvedBrand.name),
        expiryMonth: Value(expiryMonth),
        expiryYear: Value(expiryYear),
        notes: Value(notes.trim()),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteCreditCard(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.creditCard, table: 'credit_cards', id: id);
  }

  // ---------- domains ----------

  Future<int> addDomain({
    required String name,
    String registrar = '',
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    int? creditCardId,
    int? staticIpId,
    List<String>? nameservers,
    String? mailInboxUrl,
    List<DomainMailboxEntry>? mailboxEmails,
    String mailNotes = '',
    String registryStatus = '',
    Map<String, String>? mailboxInvites,
    String notes = '',
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db
        .into(db.domains)
        .insert(
          DomainsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            name: name.trim(),
            registrar: Value(registrar.trim()),
            openedOn: Value(openedOn),
            expiryDate: Value(expiryDate),
            fee: Value(fee),
            currency: Value(currency.code),
            billingCycle: Value(billingCycle.name),
            creditCardId: Value(creditCardId),
            staticIpId: Value(staticIpId),
            nameservers: Value(encodeNameservers(nameservers ?? const [])),
            mailInboxUrl: Value((mailInboxUrl ?? '').trim().isEmpty ? null : mailInboxUrl!.trim()),
            mailboxEmails: Value(encodeMailboxEmails(mailboxEmails ?? const [])),
            mailNotes: Value(mailNotes.trim()),
            registryStatus: Value(registryStatus.trim()),
            mailboxInvites: mailboxInvites == null
                ? const Value.absent()
                : Value(encodeInviteMap(mailboxInvites)),
            notes: Value(notes.trim()),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateDomain({
    required int id,
    required String name,
    String registrar = '',
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    int? creditCardId,
    int? staticIpId,
    List<String>? nameservers,
    String? mailInboxUrl,
    List<DomainMailboxEntry>? mailboxEmails,
    String? mailNotes,
    String? registryStatus,
    Map<String, String>? mailboxInvites,
    String notes = '',
    DateTime? updatedAt,
  }) async {
    await (db.update(db.domains)..where((t) => t.id.equals(id))).write(
      DomainsCompanion(
        name: Value(name.trim()),
        registrar: Value(registrar.trim()),
        openedOn: Value(openedOn),
        expiryDate: Value(expiryDate),
        fee: Value(fee),
        currency: Value(currency.code),
        billingCycle: Value(billingCycle.name),
        creditCardId: Value(creditCardId),
        staticIpId: Value(staticIpId),
        nameservers: nameservers == null ? const Value.absent() : Value(encodeNameservers(nameservers)),
        mailInboxUrl: mailInboxUrl == null
            ? const Value.absent()
            : Value(mailInboxUrl.trim().isEmpty ? null : mailInboxUrl.trim()),
        mailboxEmails: mailboxEmails == null ? const Value.absent() : Value(encodeMailboxEmails(mailboxEmails)),
        mailNotes: mailNotes == null ? const Value.absent() : Value(mailNotes.trim()),
        registryStatus: registryStatus == null ? const Value.absent() : Value(registryStatus.trim()),
        mailboxInvites: mailboxInvites == null
            ? const Value.absent()
            : Value(encodeInviteMap(mailboxInvites)),
        notes: Value(notes.trim()),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteDomain(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.domain, table: 'domains', id: id);
  }

  // ---------- static IPs ----------

  Future<int> addStaticIp({
    required String address,
    String provider = '',
    String region = '',
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    int? serverId,
    int? domainId,
    String linkedEmail = '',
    int? port,
    String username = '',
    String password = '',
    String planType = '',
    String bandwidth = '',
    String protocol = '',
    String notes = '',
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db
        .into(db.staticIps)
        .insert(
          StaticIpsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            address: address.trim(),
            port: Value(port),
            username: Value(username.trim()),
            password: Value(password),
            provider: Value(provider.trim()),
            region: Value(region.trim()),
            openedOn: Value(openedOn),
            expiryDate: Value(expiryDate),
            fee: Value(fee),
            currency: Value(currency.code),
            billingCycle: Value(billingCycle.name),
            serverId: Value(serverId),
            domainId: Value(domainId),
            linkedEmail: Value(linkedEmail.trim()),
            planType: Value(planType.trim()),
            bandwidth: Value(bandwidth.trim()),
            protocol: Value(protocol.trim()),
            notes: Value(notes.trim()),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateStaticIp({
    required int id,
    required String address,
    String provider = '',
    String region = '',
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    int? serverId,
    int? domainId,
    String linkedEmail = '',
    int? port,
    String username = '',
    String password = '',
    String planType = '',
    String bandwidth = '',
    String protocol = '',
    String notes = '',
    DateTime? updatedAt,
  }) async {
    await (db.update(db.staticIps)..where((t) => t.id.equals(id))).write(
      StaticIpsCompanion(
        address: Value(address.trim()),
        port: Value(port),
        username: Value(username.trim()),
        password: Value(password),
        provider: Value(provider.trim()),
        region: Value(region.trim()),
        openedOn: Value(openedOn),
        expiryDate: Value(expiryDate),
        fee: Value(fee),
        currency: Value(currency.code),
        billingCycle: Value(billingCycle.name),
        serverId: Value(serverId),
        domainId: Value(domainId),
        linkedEmail: Value(linkedEmail.trim()),
        planType: Value(planType.trim()),
        bandwidth: Value(bandwidth.trim()),
        protocol: Value(protocol.trim()),
        notes: Value(notes.trim()),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteStaticIp(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.staticIp, table: 'static_ips', id: id);
  }

  // ---------- servers ----------

  Future<int> addServer({
    required String name,
    String provider = '',
    String primaryIp = '',
    String region = '',
    String specs = '',
    String? panelUrl,
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    String notes = '',
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db
        .into(db.servers)
        .insert(
          ServersCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            name: name.trim(),
            provider: Value(provider.trim()),
            primaryIp: Value(primaryIp.trim()),
            region: Value(region.trim()),
            specs: Value(specs.trim()),
            panelUrl: Value(panelUrl?.trim().isEmpty == true ? null : panelUrl?.trim()),
            openedOn: Value(openedOn),
            expiryDate: Value(expiryDate),
            fee: Value(fee),
            currency: Value(currency.code),
            billingCycle: Value(billingCycle.name),
            notes: Value(notes.trim()),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateServer({
    required int id,
    required String name,
    String provider = '',
    String primaryIp = '',
    String region = '',
    String specs = '',
    String? panelUrl,
    String? openedOn,
    String? expiryDate,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.yearly,
    String notes = '',
    DateTime? updatedAt,
  }) async {
    await (db.update(db.servers)..where((t) => t.id.equals(id))).write(
      ServersCompanion(
        name: Value(name.trim()),
        provider: Value(provider.trim()),
        primaryIp: Value(primaryIp.trim()),
        region: Value(region.trim()),
        specs: Value(specs.trim()),
        panelUrl: Value(panelUrl?.trim().isEmpty == true ? null : panelUrl?.trim()),
        openedOn: Value(openedOn),
        expiryDate: Value(expiryDate),
        fee: Value(fee),
        currency: Value(currency.code),
        billingCycle: Value(billingCycle.name),
        notes: Value(notes.trim()),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteServer(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.server, table: 'servers', id: id);
  }

  // ---------- deployed apps ----------

  Future<int> addDeployedApp({
    required int serverId,
    required String name,
    String? url,
    String description = '',
    String? expiryDate,
    double? fee,
    MoneyCurrency? currency,
    BillingCycle? billingCycle,
    String notes = '',
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db
        .into(db.deployedApps)
        .insert(
          DeployedAppsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            serverId: serverId,
            name: name.trim(),
            url: Value(url?.trim().isEmpty == true ? null : url?.trim()),
            description: Value(description.trim()),
            expiryDate: Value(expiryDate),
            fee: Value(fee),
            currency: Value(currency?.code),
            billingCycle: Value(billingCycle?.name),
            notes: Value(notes.trim()),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateDeployedApp({
    required int id,
    required int serverId,
    required String name,
    String? url,
    String description = '',
    String? expiryDate,
    double? fee,
    MoneyCurrency? currency,
    BillingCycle? billingCycle,
    String notes = '',
    DateTime? updatedAt,
  }) async {
    await (db.update(db.deployedApps)..where((t) => t.id.equals(id))).write(
      DeployedAppsCompanion(
        serverId: Value(serverId),
        name: Value(name.trim()),
        url: Value(url?.trim().isEmpty == true ? null : url?.trim()),
        description: Value(description.trim()),
        expiryDate: Value(expiryDate),
        fee: Value(fee),
        currency: Value(currency?.code),
        billingCycle: Value(billingCycle?.name),
        notes: Value(notes.trim()),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteDeployedApp(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.deployedApp, table: 'deployed_apps', id: id);
  }

  // ---------- claude teams ----------

  Future<int> addClaudeTeam({
    required String account,
    int seatCount = 1,
    List<String>? seatEmails,
    int? creditCardId,
    String? cardNumberOverride,
    String? openedOn,
    int? domainId,
    int? staticIpId,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    String? expiryDate,
    BillingCycle billingCycle = BillingCycle.monthly,
    String notes = '',
    TeamStatus status = TeamStatus.active,
    bool isJoinedSeat = false,
    String workspaceName = '',
    int premiumSeatCount = 0,
    int standardSeatCount = 0,
    Map<String, String>? seatInvitedAt,
    String? invitedAt,
    Map<String, String>? notedMemberInvites,
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    final digits = digitsOnly(cardNumberOverride);
    return db
        .into(db.claudeTeams)
        .insert(
          ClaudeTeamsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            account: account.trim(),
            seatCount: Value(clampSeatCount(seatCount)),
            seatEmails: seatEmails == null ? const Value.absent() : Value(encodeSeatEmails(seatCount, seatEmails)),
            creditCardId: Value(creditCardId),
            cardNumberOverride: Value(digits.isEmpty ? null : digits),
            openedOn: Value(openedOn),
            domainId: Value(domainId),
            staticIpId: Value(staticIpId),
            fee: Value(fee),
            currency: Value(currency.code),
            expiryDate: Value(expiryDate),
            billingCycle: Value(billingCycle.name),
            notes: Value(notes.trim()),
            status: Value(status.name),
            isJoinedSeat: Value(isJoinedSeat),
            workspaceName: Value(workspaceName.trim()),
            premiumSeatCount: Value(premiumSeatCount),
            standardSeatCount: Value(standardSeatCount),
            seatInvitedAt: seatInvitedAt == null
                ? const Value.absent()
                : Value(encodeInviteMap(seatInvitedAt)),
            invitedAt: Value(canonicalInviteDate(invitedAt)),
            notedMemberInvites: notedMemberInvites == null
                ? const Value.absent()
                : Value(encodeInviteMap(notedMemberInvites)),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateClaudeTeam({
    required int id,
    required String account,
    int seatCount = 1,
    List<String>? seatEmails,
    int? creditCardId,
    String? cardNumberOverride,
    String? openedOn,
    int? domainId,
    int? staticIpId,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    String? expiryDate,
    BillingCycle billingCycle = BillingCycle.monthly,
    String notes = '',
    TeamStatus status = TeamStatus.active,
    bool? isJoinedSeat,
    String? workspaceName,
    int? premiumSeatCount,
    int? standardSeatCount,
    Map<String, String>? seatInvitedAt,
    String? invitedAt,
    bool updateInvitedAt = false,
    Map<String, String>? notedMemberInvites,
    DateTime? updatedAt,
  }) async {
    final digits = digitsOnly(cardNumberOverride);
    await (db.update(db.claudeTeams)..where((t) => t.id.equals(id))).write(
      ClaudeTeamsCompanion(
        account: Value(account.trim()),
        seatCount: Value(clampSeatCount(seatCount)),
        seatEmails: seatEmails == null
            ? const Value.absent()
            : Value(encodeSeatEmails(seatCount, seatEmails)),
        creditCardId: Value(creditCardId),
        cardNumberOverride: Value(digits.isEmpty ? null : digits),
        openedOn: Value(openedOn),
        domainId: Value(domainId),
        staticIpId: Value(staticIpId),
        fee: Value(fee),
        currency: Value(currency.code),
        expiryDate: Value(expiryDate),
        billingCycle: Value(billingCycle.name),
        notes: Value(notes.trim()),
        status: Value(status.name),
        isJoinedSeat: isJoinedSeat == null ? const Value.absent() : Value(isJoinedSeat),
        workspaceName: workspaceName == null
            ? const Value.absent()
            : Value(workspaceName.trim()),
        premiumSeatCount:
            premiumSeatCount == null ? const Value.absent() : Value(premiumSeatCount),
        standardSeatCount: standardSeatCount == null
            ? const Value.absent()
            : Value(standardSeatCount),
        seatInvitedAt: seatInvitedAt == null
            ? const Value.absent()
            : Value(encodeInviteMap(seatInvitedAt)),
        invitedAt: updateInvitedAt
            ? Value(canonicalInviteDate(invitedAt))
            : const Value.absent(),
        notedMemberInvites: notedMemberInvites == null
            ? const Value.absent()
            : Value(encodeInviteMap(notedMemberInvites)),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  /// 把成员挂到一个管理员团队的席位上，或从所有管理员席位里拿掉。
  /// 不新建 Claude Team 记录，团队详情和子号卡片读的是同一份 seatEmails。
  Future<void> bindMember({required String email, int? teamId}) async {
    final normalized = normalizeMemberEmail(email);
    if (!normalized.contains('@')) return;
    final snap = await fetchSnapshot();
    if (isManagedAdminEmail(normalized, snap.teams)) return;
    if (teamId != null) {
      final target = snap.teamById(teamId);
      if (target == null || target.isJoinedSeat) return;
    }
    final current = memberByEmail(snap.members, normalized);
    final invite = current?.invitedAt;

    for (final team in snap.managedTeams) {
      if (team.id == teamId) continue;
      final emails = filledSeatEmails(team);
      if (!emails.any((item) => normalizeMemberEmail(item) == normalized)) {
        continue;
      }
      final next = [
        for (final item in decodeSeatEmails(team.seatEmails))
          if (normalizeMemberEmail(item) != normalized) item,
      ];
      final invites = decodeInviteMap(team.seatInvitedAt)..remove(normalized);
      await _writeTeamSeats(team, next, invites);
    }

    if (teamId == null) return;
    final target = await _teamById(teamId);
    if (target == null || target.isJoinedSeat) return;
    final emails = [...decodeSeatEmails(target.seatEmails)];
    if (!emails.any((item) => normalizeMemberEmail(item) == normalized)) {
      final slot = emails.indexWhere((item) => item.trim().isEmpty);
      final stored = email.trim().toLowerCase();
      if (slot >= 0) {
        emails[slot] = stored;
      } else {
        emails.add(stored);
      }
    }
    final seatCount = emails.length > target.seatCount
        ? emails.length
        : target.seatCount;
    final invites = decodeInviteMap(target.seatInvitedAt);
    if (invite == null) {
      invites.remove(normalized);
    } else {
      invites[normalized] = invite;
    }
    await _writeTeamSeats(
      target,
      alignSeatEmailSlots(seatCount, emails),
      invites,
      seatCount: seatCount,
    );
  }

  /// 邀请日写在已经代表这个成员的记录上，不另建一条成员。
  Future<void> setMemberInvitedAt({
    required String email,
    String? invitedAt,
  }) async {
    final normalized = normalizeMemberEmail(email);
    if (!normalized.contains('@')) return;
    final date = canonicalInviteDate(invitedAt);
    final snap = await fetchSnapshot();
    if (memberByEmail(snap.members, normalized) == null) return;

    for (final team in snap.managedTeams) {
      final seats = {
        for (final item in filledSeatEmails(team)) normalizeMemberEmail(item),
      };
      final inSeats = seats.contains(normalized);
      final inNotes = team.notes.toLowerCase().contains(normalized);
      final seatMap = decodeInviteMap(team.seatInvitedAt);
      final notedMap = decodeInviteMap(team.notedMemberInvites);
      final hadSeat = seatMap.containsKey(normalized);
      final hadNoted = notedMap.containsKey(normalized);
      if (!inSeats && !inNotes && !hadSeat && !hadNoted) continue;
      if (inSeats || hadSeat) {
        if (date == null) {
          seatMap.remove(normalized);
        } else {
          seatMap[normalized] = date;
        }
      }
      if (inNotes || hadNoted) {
        if (date == null) {
          notedMap.remove(normalized);
        } else {
          notedMap[normalized] = date;
        }
      }
      await (db.update(db.claudeTeams)..where((t) => t.id.equals(team.id))).write(
        ClaudeTeamsCompanion(
          seatInvitedAt: Value(encodeInviteMap(seatMap)),
          notedMemberInvites: Value(encodeInviteMap(notedMap)),
          updatedAt: Value(utcNow()),
        ),
      );
    }

    for (final team in snap.joinedSeats) {
      if (normalizeMemberEmail(team.account) != normalized) continue;
      await (db.update(db.claudeTeams)..where((t) => t.id.equals(team.id))).write(
        ClaudeTeamsCompanion(
          invitedAt: Value(date),
          updatedAt: Value(utcNow()),
        ),
      );
    }

    for (final domain in snap.domains) {
      final listed = decodeMailboxEmails(domain.mailboxEmails).any(
        (box) => normalizeMemberEmail(box.email) == normalized,
      );
      final map = decodeInviteMap(domain.mailboxInvites);
      if (!listed && !map.containsKey(normalized)) continue;
      if (date == null) {
        map.remove(normalized);
      } else {
        map[normalized] = date;
      }
      await (db.update(db.domains)..where((t) => t.id.equals(domain.id))).write(
        DomainsCompanion(
          mailboxInvites: Value(encodeInviteMap(map)),
          updatedAt: Value(utcNow()),
        ),
      );
    }
  }

  Future<ClaudeTeam?> _teamById(int id) {
    return (db.select(db.claudeTeams)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> _writeTeamSeats(
    ClaudeTeam team,
    List<String> emails,
    Map<String, String> invites, {
    int? seatCount,
  }) async {
    final count = clampSeatCount(seatCount ?? team.seatCount);
    await (db.update(db.claudeTeams)..where((t) => t.id.equals(team.id))).write(
      ClaudeTeamsCompanion(
        seatCount: Value(count),
        seatEmails: Value(encodeSeatEmails(count, emails)),
        seatInvitedAt: Value(encodeInviteMap(invites)),
        updatedAt: Value(utcNow()),
      ),
    );
  }

  Future<void> deleteClaudeTeam(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.claudeTeam, table: 'claude_teams', id: id);
  }

  // ---------- ledger ----------


  Future<int> addSubscription({
    required String name,
    String account = '',
    int? creditCardId,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.monthly,
    String? expiryDate,
    String notes = '',
    TeamStatus status = TeamStatus.active,
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db.into(db.subscriptions).insert(
      SubscriptionsCompanion.insert(
        id: id == null ? const Value.absent() : Value(id),
        guid: Value(_newGuid(guid)),
        name: name.trim(),
        account: Value(account.trim()),
        creditCardId: Value(creditCardId),
        fee: Value(fee),
        currency: Value(currency.code),
        billingCycle: Value(billingCycle.name),
        expiryDate: Value(expiryDate),
        notes: Value(notes.trim()),
        status: Value(status.name),
        isDemo: Value(isDemo),
        createdAt: createdAt ?? now,
        updatedAt: updatedAt ?? now,
      ),
    );
  }

  Future<void> updateSubscription({
    required int id,
    required String name,
    String account = '',
    int? creditCardId,
    double? fee,
    MoneyCurrency currency = MoneyCurrency.usd,
    BillingCycle billingCycle = BillingCycle.monthly,
    String? expiryDate,
    String notes = '',
    TeamStatus status = TeamStatus.active,
    DateTime? updatedAt,
  }) async {
    await (db.update(db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(
        name: Value(name.trim()),
        account: Value(account.trim()),
        creditCardId: Value(creditCardId),
        fee: Value(fee),
        currency: Value(currency.code),
        billingCycle: Value(billingCycle.name),
        expiryDate: Value(expiryDate),
        notes: Value(notes.trim()),
        status: Value(status.name),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteSubscription(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.subscription, table: 'subscriptions', id: id);
  }

  Future<int> addLedgerEntry({
    required LedgerType type,
    required double amount,
    required MoneyCurrency currency,
    required String date,
    String category = '',
    ResourceType? linkedType,
    int? linkedId,
    String notes = '',
    bool autoGenerated = false,
    LedgerCadence cadence = LedgerCadence.recurring,
    bool isEstimate = false,
    bool isDemo = false,
    int? id,
    DateTime? createdAt,
    String? guid,
    DateTime? updatedAt,
  }) {
    final now = utcNow();
    return db
        .into(db.ledgerEntries)
        .insert(
          LedgerEntriesCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            guid: Value(_newGuid(guid)),
            type: type.name,
            amount: amount,
            currency: Value(currency.code),
            date: date,
            category: Value(category.trim()),
            linkedType: Value(linkedType?.name),
            linkedId: Value(linkedId),
            notes: Value(notes.trim()),
            autoGenerated: Value(autoGenerated),
            cadence: Value(cadence.name),
            isEstimate: Value(isEstimate),
            isDemo: Value(isDemo),
            createdAt: createdAt ?? now,
            updatedAt: updatedAt ?? now,
          ),
        );
  }

  Future<void> updateLedgerEntry({
    required int id,
    required LedgerType type,
    required double amount,
    required MoneyCurrency currency,
    required String date,
    String category = '',
    ResourceType? linkedType,
    int? linkedId,
    String notes = '',
    LedgerCadence cadence = LedgerCadence.recurring,
    bool isEstimate = false,
    DateTime? updatedAt,
  }) async {
    await (db.update(db.ledgerEntries)..where((t) => t.id.equals(id))).write(
      LedgerEntriesCompanion(
        type: Value(type.name),
        amount: Value(amount),
        currency: Value(currency.code),
        date: Value(date),
        category: Value(category.trim()),
        linkedType: Value(linkedType?.name),
        linkedId: Value(linkedId),
        notes: Value(notes.trim()),
        cadence: Value(cadence.name),
        isEstimate: Value(isEstimate),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteLedgerEntry(int id) async {
    await _deleteByIdWithTombstone(entityType: SyncEntityType.ledgerEntry, table: 'ledger_entries', id: id);
  }

  // ---------- ledger categories ----------

  Future<int> addLedgerCategory({
    required String name,
    CategoryApplies appliesTo = CategoryApplies.both,
    bool isPreset = false,
    bool isDisabled = false,
    int sortOrder = 200,
    String? guid,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? id,
  }) {
    final now = utcNow();
    return db.into(db.ledgerCategoriesTable).insert(
      LedgerCategoriesTableCompanion.insert(
        id: id == null ? const Value.absent() : Value(id),
        guid: Value(_newGuid(guid)),
        name: name.trim(),
        appliesTo: Value(appliesTo.name),
        isPreset: Value(isPreset),
        isDisabled: Value(isDisabled),
        sortOrder: Value(sortOrder),
        createdAt: createdAt ?? now,
        updatedAt: updatedAt ?? now,
      ),
    );
  }

  Future<void> updateLedgerCategory({
    required int id,
    String? name,
    CategoryApplies? appliesTo,
    bool? isDisabled,
    int? sortOrder,
    DateTime? updatedAt,
  }) async {
    await (db.update(db.ledgerCategoriesTable)..where((t) => t.id.equals(id))).write(
      LedgerCategoriesTableCompanion(
        name: name == null ? const Value.absent() : Value(name.trim()),
        appliesTo: appliesTo == null ? const Value.absent() : Value(appliesTo.name),
        isDisabled: isDisabled == null ? const Value.absent() : Value(isDisabled),
        sortOrder: sortOrder == null ? const Value.absent() : Value(sortOrder),
        updatedAt: Value(updatedAt ?? utcNow()),
      ),
    );
  }

  Future<void> deleteLedgerCategory(int id) async {
    await _deleteByIdWithTombstone(
      entityType: SyncEntityType.ledgerCategory,
      table: 'ledger_categories',
      id: id,
    );
  }

  Future<bool> categoryIsInUse(String name) async {
    final rows = await (db.select(db.ledgerEntries)
          ..where((t) => t.category.equals(name)))
        .get();
    return rows.isNotEmpty;
  }


  /// Update expiry and optionally write a renewal expense.
  Future<void> recordRenewal({
    required ResourceType type,
    required int id,
    required String newExpiry,
    bool writeLedger = true,
    double? amount,
    MoneyCurrency? currency,
    String notes = '',
    String? date,
  }) async {
    await db.transaction(() async {
      await _writeExpiry(type, id, newExpiry);
      if (writeLedger && amount != null && amount != 0 && currency != null) {
        await addLedgerEntry(
          type: LedgerType.expense,
          amount: amount,
          currency: currency,
          date: date ?? formatIso(today()),
          category: LedgerCategories.forRenewal(type),
          linkedType: type,
          linkedId: id,
          notes: notes.trim().isEmpty ? '续费至 $newExpiry' : notes.trim(),
          autoGenerated: true,
          cadence: LedgerCadence.recurring,
          isEstimate: false,
        );
      }
    });
  }

  Future<void> _writeExpiry(ResourceType type, int id, String newExpiry) async {
    final now = Value(utcNow());
    switch (type) {
      case ResourceType.domain:
        await (db.update(db.domains)..where((t) => t.id.equals(id))).write(
          DomainsCompanion(expiryDate: Value(newExpiry), updatedAt: now),
        );
      case ResourceType.staticIp:
        await (db.update(db.staticIps)..where((t) => t.id.equals(id))).write(
          StaticIpsCompanion(expiryDate: Value(newExpiry), updatedAt: now),
        );
      case ResourceType.server:
        await (db.update(db.servers)..where((t) => t.id.equals(id))).write(
          ServersCompanion(expiryDate: Value(newExpiry), updatedAt: now),
        );
      case ResourceType.deployedApp:
        await (db.update(db.deployedApps)..where((t) => t.id.equals(id))).write(
          DeployedAppsCompanion(expiryDate: Value(newExpiry), updatedAt: now),
        );
      case ResourceType.claudeTeam:
        await (db.update(db.claudeTeams)..where((t) => t.id.equals(id))).write(
          ClaudeTeamsCompanion(
            expiryDate: Value(newExpiry),
            status: const Value('active'),
            updatedAt: now,
          ),
        );
      case ResourceType.subscription:
        await (db.update(db.subscriptions)..where((t) => t.id.equals(id))).write(
          SubscriptionsCompanion(
            expiryDate: Value(newExpiry),
            status: const Value('active'),
            updatedAt: now,
          ),
        );
      case ResourceType.creditCard:
        break;
    }
  }

  /// One-shot wizard: create or reuse domain / card / IP, then the team.
  Future<int> openClaudeTeamBundle({
    required String account,
    int seatCount = 1,
    List<String>? seatEmails,
    required String teamOpenedOn,
    required String teamExpiry,
    double? teamFee,
    MoneyCurrency teamCurrency = MoneyCurrency.usd,
    BillingCycle teamCycle = BillingCycle.monthly,
    String teamNotes = '',
    int? existingCardId,
    String? newCardNickname,
    String? newCardNumber,
    CardBrand? newCardBrand,
    int? newCardExpiryMonth,
    int? newCardExpiryYear,
    int? existingDomainId,
    String? newDomainName,
    String? newDomainRegistrar,
    String? newDomainOpenedOn,
    String? newDomainExpiry,
    double? newDomainFee,
    MoneyCurrency newDomainCurrency = MoneyCurrency.usd,
    BillingCycle newDomainCycle = BillingCycle.yearly,
    int? existingIpId,
    String? newIpAddress,
    String? newIpProvider,
    String? newIpRegion,
    String? newIpOpenedOn,
    String? newIpExpiry,
    double? newIpFee,
    MoneyCurrency newIpCurrency = MoneyCurrency.usd,
    BillingCycle newIpCycle = BillingCycle.yearly,
    bool recordInitialExpenses = true,
    bool isDemo = false,
  }) async {
    return db.transaction(() async {
      var cardId = existingCardId;
      if (cardId == null &&
          (newCardNickname != null && newCardNickname.trim().isNotEmpty)) {
        cardId = await addCreditCard(
          nickname: newCardNickname,
          fullNumber: newCardNumber,
          brand: newCardBrand,
          expiryMonth: newCardExpiryMonth,
          expiryYear: newCardExpiryYear,
          isDemo: isDemo,
        );
      }

      var ipId = existingIpId;
      if (ipId == null &&
          newIpAddress != null &&
          newIpAddress.trim().isNotEmpty) {
        ipId = await addStaticIp(
          address: newIpAddress,
          provider: newIpProvider ?? '',
          region: newIpRegion ?? '',
          openedOn: newIpOpenedOn,
          expiryDate: newIpExpiry,
          fee: newIpFee,
          currency: newIpCurrency,
          billingCycle: newIpCycle,
          isDemo: isDemo,
        );
        if (recordInitialExpenses && newIpFee != null && newIpFee > 0) {
          await addLedgerEntry(
            type: LedgerType.expense,
            amount: newIpFee,
            currency: newIpCurrency,
            date: newIpOpenedOn ?? formatIso(today()),
            category: LedgerCategories.purchase,
            linkedType: ResourceType.staticIp,
            linkedId: ipId,
            notes: '开通静态 IP ${newIpAddress.trim()}',
            autoGenerated: true,
            isDemo: isDemo,
          );
        }
      }

      var domainId = existingDomainId;
      if (domainId == null &&
          newDomainName != null &&
          newDomainName.trim().isNotEmpty) {
        domainId = await addDomain(
          name: newDomainName,
          registrar: newDomainRegistrar ?? '',
          openedOn: newDomainOpenedOn,
          expiryDate: newDomainExpiry,
          fee: newDomainFee,
          currency: newDomainCurrency,
          billingCycle: newDomainCycle,
          creditCardId: cardId,
          staticIpId: ipId,
          isDemo: isDemo,
        );
        if (recordInitialExpenses && newDomainFee != null && newDomainFee > 0) {
          await addLedgerEntry(
            type: LedgerType.expense,
            amount: newDomainFee,
            currency: newDomainCurrency,
            date: newDomainOpenedOn ?? formatIso(today()),
            category: LedgerCategories.purchase,
            linkedType: ResourceType.domain,
            linkedId: domainId,
            notes: '购买域名 ${newDomainName.trim()}',
            autoGenerated: true,
            isDemo: isDemo,
          );
        }
      } else if (domainId != null) {
        final domain = await (db.select(
          db.domains,
        )..where((t) => t.id.equals(domainId!))).getSingle();
        await updateDomain(
          id: domain.id,
          name: domain.name,
          registrar: domain.registrar,
          openedOn: domain.openedOn,
          expiryDate: domain.expiryDate,
          fee: domain.fee,
          currency: MoneyCurrency.fromCode(domain.currency),
          billingCycle: BillingCycle.fromName(domain.billingCycle),
          creditCardId: cardId ?? domain.creditCardId,
          staticIpId: ipId ?? domain.staticIpId,
          notes: domain.notes,
        );
      }

      final teamId = await addClaudeTeam(
        account: account,
        seatCount: seatCount,
        seatEmails: seatEmails,
        creditCardId: cardId,
        openedOn: teamOpenedOn,
        domainId: domainId,
        staticIpId: ipId,
        fee: teamFee,
        currency: teamCurrency,
        expiryDate: teamExpiry,
        billingCycle: teamCycle,
        notes: teamNotes,
        isDemo: isDemo,
      );
      if (recordInitialExpenses && teamFee != null && teamFee > 0) {
        await addLedgerEntry(
          type: LedgerType.expense,
          amount: teamFee,
          currency: teamCurrency,
          date: teamOpenedOn,
          category: LedgerCategories.purchase,
          linkedType: ResourceType.claudeTeam,
          linkedId: teamId,
          notes: '开通 Claude Team $account',
          autoGenerated: true,
          isDemo: isDemo,
        );
      }
      return teamId;
    });
  }

  Future<int> deleteDemoRows() async {
    var n = 0;
    n += await (db.delete(db.ledgerEntries)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.subscriptions)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.claudeTeams)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.deployedApps)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.domains)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.staticIps)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.servers)..where((t) => t.isDemo.equals(true))).go();
    n += await (db.delete(db.creditCards)..where((t) => t.isDemo.equals(true))).go();
    return n;
  }

  Future<void> clearAll() async {
    await db.transaction(() async {
      await db.delete(db.ledgerEntries).go();
      await db.delete(db.ledgerCategoriesTable).go();
      await db.delete(db.subscriptions).go();
      await db.delete(db.claudeTeams).go();
      await db.delete(db.deployedApps).go();
      await db.delete(db.domains).go();
      await db.delete(db.staticIps).go();
      await db.delete(db.servers).go();
      await db.delete(db.creditCards).go();
      await db.delete(db.syncTombstones).go();
    });
  }
}

List<Billable> collectBillables(InventorySnapshot snap) {
  final items = <Billable>[];

  void add({
    double? fee,
    required String currency,
    required String cycle,
    String? expiry,
    String? openedOn,
  }) {
    final date = resolvedExpiry(
      expiryDate: expiry,
      openedOn: openedOn,
      billingCycle: cycle,
    );
    if (fee == null || fee == 0 || date == null) return;
    items.add(
      Billable(
        fee: fee,
        currency: MoneyCurrency.fromCode(currency),
        cycle: BillingCycle.fromName(cycle),
        expiry: date,
        openedOn: parseIsoDate(openedOn),
      ),
    );
  }

  for (final e in snap.domains) {
    add(
      fee: e.fee,
      currency: e.currency,
      cycle: e.billingCycle,
      expiry: e.expiryDate,
      openedOn: e.openedOn,
    );
  }
  for (final e in snap.ips) {
    add(
      fee: e.fee,
      currency: e.currency,
      cycle: e.billingCycle,
      expiry: e.expiryDate,
      openedOn: e.openedOn,
    );
  }
  for (final e in snap.servers) {
    add(
      fee: e.fee,
      currency: e.currency,
      cycle: e.billingCycle,
      expiry: e.expiryDate,
      openedOn: e.openedOn,
    );
  }
  for (final e in snap.apps) {
    if (e.fee == null || e.currency == null || e.billingCycle == null) continue;
    add(
      fee: e.fee,
      currency: e.currency!,
      cycle: e.billingCycle!,
      expiry: e.expiryDate,
    );
  }
  for (final e in snap.teams) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    // 加入的席位不自动按费用生成估算。
    if (e.isJoinedSeat) continue;
    add(
      fee: e.fee,
      currency: e.currency,
      cycle: e.billingCycle,
      expiry: e.expiryDate,
      openedOn: e.openedOn,
    );
  }
  for (final e in snap.subscriptions) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    add(
      fee: e.fee,
      currency: e.currency,
      cycle: e.billingCycle,
      expiry: e.expiryDate,
    );
  }
  return items;
}

List<UpcomingItem> collectUpcoming(
  InventorySnapshot snap, {
  required int windowDays,
  DateTime? from,
}) {
  final origin = from ?? today();
  final items = <UpcomingItem>[];

  void add({
    required ResourceType type,
    required int id,
    required String title,
    required String subtitle,
    required String? expiryRaw,
    String? openedOn,
    String? billingCycle,
    double? fee,
    String? currency,
  }) {
    final expiry = resolvedExpiry(
      expiryDate: expiryRaw,
      openedOn: openedOn,
      billingCycle: billingCycle,
    );
    if (expiry == null) return;
    if (!isWithinWindow(expiry, windowDays, from: origin)) return;
    items.add(
      UpcomingItem(
        type: type,
        id: id,
        title: title,
        subtitle: subtitle,
        expiry: expiry,
        level: expiryLevelOf(expiry, from: origin),
        fee: fee,
        currency: currency == null ? null : MoneyCurrency.fromCode(currency),
      ),
    );
  }

  for (final e in snap.domains) {
    add(
      type: ResourceType.domain,
      id: e.id,
      title: e.name,
      subtitle: e.registrar.isEmpty ? '域名' : '域名 · ${e.registrar}',
      expiryRaw: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
      fee: e.fee,
      currency: e.currency,
    );
  }
  for (final e in snap.ips) {
    add(
      type: ResourceType.staticIp,
      id: e.id,
      title: e.address,
      subtitle: e.provider.isEmpty ? '静态 IP' : '静态 IP · ${e.provider}',
      expiryRaw: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
      fee: e.fee,
      currency: e.currency,
    );
  }
  for (final e in snap.servers) {
    add(
      type: ResourceType.server,
      id: e.id,
      title: e.name,
      subtitle: e.provider.isEmpty ? '服务器' : '服务器 · ${e.provider}',
      expiryRaw: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
      fee: e.fee,
      currency: e.currency,
    );
  }
  for (final e in snap.apps) {
    final server = snap.serverById(e.serverId);
    add(
      type: ResourceType.deployedApp,
      id: e.id,
      title: e.name,
      subtitle: '部署应用 · ${server?.name ?? '服务器 #${e.serverId}'}',
      expiryRaw: e.expiryDate,
      fee: e.fee,
      currency: e.currency,
    );
  }
  for (final e in snap.teams) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    final domain = snap.domainById(e.domainId);
    if (e.isJoinedSeat) {
      final title = e.workspaceName.trim().isNotEmpty
          ? e.workspaceName.trim()
          : e.account;
      add(
        type: ResourceType.claudeTeam,
        id: e.id,
        title: title,
        subtitle: '成员',
        expiryRaw: e.expiryDate,
        fee: null,
        currency: null,
      );
      continue;
    }
    add(
      type: ResourceType.claudeTeam,
      id: e.id,
      title: e.account,
      subtitle: domain == null ? '团队' : '团队  ${domain.name}',
      expiryRaw: e.expiryDate,
      openedOn: e.openedOn,
      billingCycle: e.billingCycle,
      fee: e.fee,
      currency: e.currency,
    );
  }
  for (final e in snap.subscriptions) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    add(
      type: ResourceType.subscription,
      id: e.id,
      title: e.name,
      subtitle: e.account.trim().isEmpty ? '订阅' : '订阅 · ${e.account}',
      expiryRaw: e.expiryDate,
      fee: e.fee,
      currency: e.currency,
    );
  }

  int rank(UpcomingItem a) {
    final days = daysUntil(a.expiry, from: origin) ?? 9999;
    return days;
  }

  items.sort((a, b) {
    final c = rank(a).compareTo(rank(b));
    if (c != 0) return c;
    return a.title.compareTo(b.title);
  });
  return items;
}


/// Home-page grouping: only categories that have records, soonest expiry first.
class DashboardEntry {
  const DashboardEntry({
    required this.type,
    required this.id,
    required this.title,
    this.subtitle,
    this.expiry,
    this.fee,
    this.currency,
    this.cycle,
  });

  final ResourceType type;
  final int id;
  final String title;
  final String? subtitle;
  final DateTime? expiry;
  final double? fee;
  final MoneyCurrency? currency;
  final BillingCycle? cycle;
}

class DashboardGroup {
  const DashboardGroup({required this.type, required this.items});

  final ResourceType type;
  final List<DashboardEntry> items;
}

int compareDashboardExpiry(DashboardEntry a, DashboardEntry b, {DateTime? from}) {
  final origin = from ?? today();
  final da = daysUntil(a.expiry, from: origin);
  final db = daysUntil(b.expiry, from: origin);
  if (da == null && db == null) return a.title.compareTo(b.title);
  if (da == null) return 1;
  if (db == null) return -1;
  final c = da.compareTo(db);
  if (c != 0) return c;
  return a.title.compareTo(b.title);
}

List<DashboardGroup> collectDashboardGroups(
  InventorySnapshot snap, {
  DateTime? from,
}) {
  final origin = from ?? today();
  final buckets = <ResourceType, List<DashboardEntry>>{
    ResourceType.claudeTeam: [],
    ResourceType.subscription: [],
    ResourceType.server: [],
    ResourceType.domain: [],
    ResourceType.staticIp: [],
    ResourceType.deployedApp: [],
  };

  for (final e in snap.teams) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    if (e.isJoinedSeat) continue;
    final domain = snap.domainById(e.domainId);
    buckets[ResourceType.claudeTeam]!.add(
      DashboardEntry(
        type: ResourceType.claudeTeam,
        id: e.id,
        title: e.account,
        subtitle: domain?.name,
        expiry: resolvedExpiry(expiryDate: e.expiryDate, openedOn: e.openedOn, billingCycle: e.billingCycle),
        fee: e.fee,
        currency: MoneyCurrency.fromCode(e.currency),
        cycle: BillingCycle.fromName(e.billingCycle),
      ),
    );
  }
  for (final e in snap.subscriptions) {
    if (TeamStatus.fromName(e.status) == TeamStatus.disabled) continue;
    buckets[ResourceType.subscription]!.add(
      DashboardEntry(
        type: ResourceType.subscription,
        id: e.id,
        title: e.name,
        subtitle: e.account.trim().isEmpty ? null : e.account,
        expiry: parseIsoDate(e.expiryDate),
        fee: e.fee,
        currency: MoneyCurrency.fromCode(e.currency),
        cycle: BillingCycle.fromName(e.billingCycle),
      ),
    );
  }
  for (final e in snap.servers) {
    buckets[ResourceType.server]!.add(
      DashboardEntry(
        type: ResourceType.server,
        id: e.id,
        title: e.name,
        subtitle: e.provider.isEmpty ? null : e.provider,
        expiry: resolvedExpiry(expiryDate: e.expiryDate, openedOn: e.openedOn, billingCycle: e.billingCycle),
        fee: e.fee,
        currency: MoneyCurrency.fromCode(e.currency),
        cycle: BillingCycle.fromName(e.billingCycle),
      ),
    );
  }
  for (final e in snap.domains) {
    buckets[ResourceType.domain]!.add(
      DashboardEntry(
        type: ResourceType.domain,
        id: e.id,
        title: e.name,
        subtitle: e.registrar.isEmpty ? null : e.registrar,
        expiry: resolvedExpiry(expiryDate: e.expiryDate, openedOn: e.openedOn, billingCycle: e.billingCycle),
        fee: e.fee,
        currency: MoneyCurrency.fromCode(e.currency),
        cycle: BillingCycle.fromName(e.billingCycle),
      ),
    );
  }
  for (final e in snap.ips) {
    buckets[ResourceType.staticIp]!.add(
      DashboardEntry(
        type: ResourceType.staticIp,
        id: e.id,
        title: e.address,
        subtitle: e.provider.isEmpty ? null : e.provider,
        expiry: resolvedExpiry(expiryDate: e.expiryDate, openedOn: e.openedOn, billingCycle: e.billingCycle),
        fee: e.fee,
        currency: MoneyCurrency.fromCode(e.currency),
        cycle: BillingCycle.fromName(e.billingCycle),
      ),
    );
  }
  for (final e in snap.apps) {
    final server = snap.serverById(e.serverId);
    buckets[ResourceType.deployedApp]!.add(
      DashboardEntry(
        type: ResourceType.deployedApp,
        id: e.id,
        title: e.name,
        subtitle: server?.name ?? '服务器 #${e.serverId}',
        expiry: parseIsoDate(e.expiryDate),
        fee: e.fee,
        currency: e.currency == null ? null : MoneyCurrency.fromCode(e.currency),
        cycle: e.billingCycle == null ? null : BillingCycle.fromName(e.billingCycle!),
      ),
    );
  }

  final groups = <DashboardGroup>[];
  for (final type in buckets.keys) {
    final items = buckets[type]!;
    if (items.isEmpty) continue;
    items.sort((a, b) => compareDashboardExpiry(a, b, from: origin));
    groups.add(DashboardGroup(type: type, items: List.unmodifiable(items)));
  }
  return groups;
}

class LedgerSummary {
  const LedgerSummary({
    required this.income,
    required this.expense,
    required this.byCategoryExpense,
    required this.byTypeExpense,
    this.estimateIncome = const {},
    this.estimateExpense = const {},
    this.estimateCount = 0,
  });

  final Map<MoneyCurrency, double> income;
  final Map<MoneyCurrency, double> expense;
  final Map<String, Map<MoneyCurrency, double>> byCategoryExpense;
  final Map<ResourceType, Map<MoneyCurrency, double>> byTypeExpense;
  final Map<MoneyCurrency, double> estimateIncome;
  final Map<MoneyCurrency, double> estimateExpense;
  final int estimateCount;

  Map<MoneyCurrency, double> get net {
    final keys = {...income.keys, ...expense.keys};
    return {
      for (final k in keys) k: (income[k] ?? 0) - (expense[k] ?? 0),
    };
  }
}

LedgerSummary summarizeLedger(
  Iterable<LedgerEntry> entries, {
  DateTime? rangeStart,
  DateTime? rangeEnd,
}) {
  final income = <MoneyCurrency, double>{};
  final expense = <MoneyCurrency, double>{};
  final estimateIncome = <MoneyCurrency, double>{};
  final estimateExpense = <MoneyCurrency, double>{};
  var estimateCount = 0;
  final byCat = <String, Map<MoneyCurrency, double>>{};
  final byType = <ResourceType, Map<MoneyCurrency, double>>{};
  for (final e in entries) {
    final date = parseIsoDate(e.date);
    if (date == null) continue;
    if (rangeStart != null && date.isBefore(dateOnly(rangeStart))) continue;
    if (rangeEnd != null && date.isAfter(dateOnly(rangeEnd))) continue;
    final c = MoneyCurrency.fromCode(e.currency);
    if (e.isEstimate) {
      estimateCount += 1;
      if (e.type == LedgerType.income.name) {
        estimateIncome[c] = (estimateIncome[c] ?? 0) + e.amount;
      } else {
        estimateExpense[c] = (estimateExpense[c] ?? 0) + e.amount;
      }
      continue;
    }
    if (e.type == LedgerType.income.name) {
      income[c] = (income[c] ?? 0) + e.amount;
    } else {
      expense[c] = (expense[c] ?? 0) + e.amount;
      final cat = e.category.isEmpty ? '未分类' : e.category;
      byCat.putIfAbsent(cat, () => {});
      byCat[cat]![c] = (byCat[cat]![c] ?? 0) + e.amount;
      final rt = ResourceType.fromName(e.linkedType);
      if (rt != null) {
        byType.putIfAbsent(rt, () => {});
        byType[rt]![c] = (byType[rt]![c] ?? 0) + e.amount;
      }
    }
  }
  return LedgerSummary(
    income: income,
    expense: expense,
    byCategoryExpense: byCat,
    byTypeExpense: byType,
    estimateIncome: estimateIncome,
    estimateExpense: estimateExpense,
    estimateCount: estimateCount,
  );
}

import 'dart:convert';
import 'package:drift/drift.dart';
import '../core/clock.dart';
import '../core/enums.dart';
import '../core/lww.dart';
import '../core/mailboxes.dart';
import '../core/members.dart';
import '../core/seats.dart';
import 'app_database.dart';
import 'repository.dart';

class SyncApplyResult {
  const SyncApplyResult({
    required this.applied,
    required this.skipped,
    required this.deleted,
  });

  final int applied;
  final int skipped;
  final int deleted;
}

const _typeOrder = [
  SyncEntityType.creditCard,
  SyncEntityType.server,
  SyncEntityType.staticIp,
  SyncEntityType.domain,
  SyncEntityType.deployedApp,
  SyncEntityType.claudeTeam,
  SyncEntityType.subscription,
  SyncEntityType.ledgerCategory,
  SyncEntityType.ledgerEntry,
];

int _typeRank(String type) {
  final i = _typeOrder.indexOf(type);
  return i < 0 ? 99 : i;
}

/// 把本机快照（不含演示数据）和墓碑编码为同步记录。关联用 guid，不依赖本机整数 id。
List<SyncRecord> buildSyncRecords(
  InventorySnapshot snap,
  List<SyncTombstone> tombstones, {
  bool includeDemo = false,
}) {
  final records = <SyncRecord>[];

  bool keepDemo(bool isDemo) => includeDemo || !isDemo;

  String? guidOfCard(int? id) =>
      id == null ? null : snap.cardById(id)?.guid;
  String? guidOfIp(int? id) => id == null ? null : snap.ipById(id)?.guid;
  String? guidOfServer(int? id) =>
      id == null ? null : snap.serverById(id)?.guid;
  String? guidOfDomain(int? id) =>
      id == null ? null : snap.domainById(id)?.guid;
  String? guidOfTeam(int? id) =>
      id == null ? null : snap.teamById(id)?.guid;
  String? guidOfApp(int? id) => id == null ? null : snap.appById(id)?.guid;
  String? guidOfSubscription(int? id) =>
      id == null ? null : snap.subscriptionById(id)?.guid;

  void add(String type, String guid, DateTime updatedAt, Map<String, dynamic> data) {
    records.add(SyncRecord(
      guid: guid,
      entityType: type,
      updatedAt: updatedAt.toUtc(),
      deleted: false,
      data: data,
    ));
  }

  for (final e in snap.cards) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.creditCard, e.guid, e.updatedAt, {
      'nickname': e.nickname,
      'lastFour': e.lastFour,
      'fullNumber': e.fullNumber,
      'brand': e.brand,
      'expiryMonth': e.expiryMonth,
      'expiryYear': e.expiryYear,
      'notes': e.notes,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.servers) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.server, e.guid, e.updatedAt, {
      'name': e.name,
      'provider': e.provider,
      'primaryIp': e.primaryIp,
      'region': e.region,
      'specs': e.specs,
      'panelUrl': e.panelUrl,
      'openedOn': e.openedOn,
      'expiryDate': e.expiryDate,
      'fee': e.fee,
      'currency': e.currency,
      'billingCycle': e.billingCycle,
      'notes': e.notes,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.ips) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.staticIp, e.guid, e.updatedAt, {
      'address': e.address,
      'port': e.port,
      'username': e.username,
      'password': e.password,
      'provider': e.provider,
      'region': e.region,
      'openedOn': e.openedOn,
      'expiryDate': e.expiryDate,
      'fee': e.fee,
      'currency': e.currency,
      'billingCycle': e.billingCycle,
      'serverGuid': guidOfServer(e.serverId),
      'domainGuid': guidOfDomain(e.domainId),
      'linkedEmail': e.linkedEmail,
      'planType': e.planType,
      'bandwidth': e.bandwidth,
      'protocol': e.protocol,
      'notes': e.notes,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.domains) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.domain, e.guid, e.updatedAt, {
      'name': e.name,
      'registrar': e.registrar,
      'openedOn': e.openedOn,
      'expiryDate': e.expiryDate,
      'fee': e.fee,
      'currency': e.currency,
      'billingCycle': e.billingCycle,
      'creditCardGuid': guidOfCard(e.creditCardId),
      'staticIpGuid': guidOfIp(e.staticIpId),
      'nameservers': decodeNameservers(e.nameservers),
      'mailInboxUrl': e.mailInboxUrl,
      'mailboxEmails': [for (final m in decodeMailboxEmails(e.mailboxEmails)) m.toJson()],
      'mailNotes': e.mailNotes,
      'registryStatus': e.registryStatus,
      'mailboxInvites': decodeInviteMap(e.mailboxInvites),
      'notes': e.notes,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.apps) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.deployedApp, e.guid, e.updatedAt, {
      'serverGuid': guidOfServer(e.serverId),
      'name': e.name,
      'url': e.url,
      'description': e.description,
      'expiryDate': e.expiryDate,
      'fee': e.fee,
      'currency': e.currency,
      'billingCycle': e.billingCycle,
      'notes': e.notes,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.teams) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.claudeTeam, e.guid, e.updatedAt, {
      'account': e.account,
      'seatCount': e.seatCount,
      'seatEmails': decodeSeatEmails(e.seatEmails),
      'creditCardGuid': guidOfCard(e.creditCardId),
      'cardNumberOverride': e.cardNumberOverride,
      'openedOn': e.openedOn,
      'domainGuid': guidOfDomain(e.domainId),
      'staticIpGuid': guidOfIp(e.staticIpId),
      'fee': e.fee,
      'currency': e.currency,
      'expiryDate': e.expiryDate,
      'billingCycle': e.billingCycle,
      'notes': e.notes,
      'status': e.status,
      'isJoinedSeat': e.isJoinedSeat,
      'workspaceName': e.workspaceName,
      'premiumSeatCount': e.premiumSeatCount,
      'standardSeatCount': e.standardSeatCount,
      'seatInvitedAt': decodeInviteMap(e.seatInvitedAt),
      'invitedAt': e.invitedAt,
      'notedMemberInvites': decodeInviteMap(e.notedMemberInvites),
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.subscriptions) {
    if (!keepDemo(e.isDemo)) continue;
    add(SyncEntityType.subscription, e.guid, e.updatedAt, {
      'name': e.name,
      'account': e.account,
      'creditCardGuid': guidOfCard(e.creditCardId),
      'fee': e.fee,
      'currency': e.currency,
      'billingCycle': e.billingCycle,
      'expiryDate': e.expiryDate,
      'notes': e.notes,
      'status': e.status,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.ledger) {
    if (!keepDemo(e.isDemo)) continue;
    String? linkedGuid;
    final lt = ResourceType.fromName(e.linkedType);
    if (lt != null && e.linkedId != null) {
      linkedGuid = switch (lt) {
        ResourceType.creditCard => guidOfCard(e.linkedId),
        ResourceType.domain => guidOfDomain(e.linkedId),
        ResourceType.staticIp => guidOfIp(e.linkedId),
        ResourceType.server => guidOfServer(e.linkedId),
        ResourceType.deployedApp => guidOfApp(e.linkedId),
        ResourceType.claudeTeam => guidOfTeam(e.linkedId),
        ResourceType.subscription => guidOfSubscription(e.linkedId),
      };
    }
    add(SyncEntityType.ledgerEntry, e.guid, e.updatedAt, {
      'type': e.type,
      'amount': e.amount,
      'currency': e.currency,
      'date': e.date,
      'category': e.category,
      'linkedType': e.linkedType,
      'linkedGuid': linkedGuid,
      'notes': e.notes,
      'autoGenerated': e.autoGenerated,
      'cadence': e.cadence,
      'isEstimate': e.isEstimate,
      'isDemo': e.isDemo,
      'createdAt': toUtcIso(e.createdAt),
    });
  }
  for (final e in snap.categories) {
    if (e.isPreset) continue;
    add(SyncEntityType.ledgerCategory, e.guid, e.updatedAt, {
      'name': e.name,
      'appliesTo': e.appliesTo,
      'isPreset': e.isPreset,
      'isDisabled': e.isDisabled,
      'sortOrder': e.sortOrder,
      'createdAt': toUtcIso(e.createdAt),
    });
  }

  for (final t in tombstones) {
    records.add(SyncRecord(
      guid: t.guid,
      entityType: t.entityType,
      updatedAt: t.deletedAt.toUtc(),
      deleted: true,
    ));
  }
  return records;
}

class SyncEngine {
  SyncEngine(this.repo);

  final StewardRepository repo;

  Future<List<SyncRecord>> exportRecords({bool includeDemo = false}) async {
    final snap = await repo.fetchSnapshot();
    final tombs = await repo.db.select(repo.db.syncTombstones).get();
    return buildSyncRecords(snap, tombs, includeDemo: includeDemo);
  }

  /// 按 last-write-wins 把对端记录合并进本机。
  Future<SyncApplyResult> applyIncoming(List<SyncRecord> incoming) async {
    var applied = 0;
    var skipped = 0;
    var deleted = 0;

    final snap = await repo.fetchSnapshot();
    final tombs = await repo.db.select(repo.db.syncTombstones).get();
    final tombByGuid = {for (final t in tombs) t.guid: t};
    final live = <String, _Live>{};
    void index(String type, int id, String guid, DateTime updatedAt) {
      live[guid] = _Live(type, id, updatedAt);
    }

    for (final e in snap.cards) {
      index(SyncEntityType.creditCard, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.servers) {
      index(SyncEntityType.server, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.ips) {
      index(SyncEntityType.staticIp, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.domains) {
      index(SyncEntityType.domain, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.apps) {
      index(SyncEntityType.deployedApp, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.teams) {
      index(SyncEntityType.claudeTeam, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.subscriptions) {
      index(SyncEntityType.subscription, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.ledger) {
      index(SyncEntityType.ledgerEntry, e.id, e.guid, e.updatedAt);
    }
    for (final e in snap.categories) {
      index(SyncEntityType.ledgerCategory, e.id, e.guid, e.updatedAt);
    }

    DateTime? localTime(String guid) {
      final t = tombByGuid[guid];
      final l = live[guid];
      if (t != null && l != null) {
        return t.deletedAt.toUtc().isAfter(l.updatedAt.toUtc())
            ? t.deletedAt
            : l.updatedAt;
      }
      return t?.deletedAt ?? l?.updatedAt;
    }

    final winners = <SyncRecord>[];
    for (final rec in incoming) {
      if (rec.guid.isEmpty || rec.entityType.isEmpty) {
        skipped++;
        continue;
      }
      final existingTs = localTime(rec.guid);
      if (existingTs != null &&
          !incomingWins(
            incomingUpdatedAt: rec.updatedAt,
            existingUpdatedAt: existingTs,
          )) {
        skipped++;
        continue;
      }
      winners.add(rec);
    }

    winners.sort((a, b) {
      if (a.deleted != b.deleted) return a.deleted ? -1 : 1;
      return _typeRank(a.entityType).compareTo(_typeRank(b.entityType));
    });

    // guid -> local id, updated as we insert
    final idByGuid = <String, int>{
      for (final e in live.entries) e.key: e.value.id,
    };

    int? resolve(String? guid) {
      if (guid == null || guid.isEmpty) return null;
      return idByGuid[guid];
    }

    await repo.db.transaction(() async {
      for (final rec in winners) {
        if (rec.deleted) {
          final existing = live[rec.guid];
          if (existing != null) {
            // Use raw delete to avoid a second tombstone with "now".
            await _rawDelete(existing.type, existing.id);
            live.remove(rec.guid);
            idByGuid.remove(rec.guid);
          }
          await repo.recordTombstone(
            rec.guid,
            rec.entityType,
            deletedAt: rec.updatedAt,
          );
          tombByGuid[rec.guid] = SyncTombstone(
            guid: rec.guid,
            entityType: rec.entityType,
            deletedAt: rec.updatedAt,
          );
          deleted++;
          applied++;
          continue;
        }

        await (repo.db.delete(repo.db.syncTombstones)
              ..where((t) => t.guid.equals(rec.guid)))
            .go();
        tombByGuid.remove(rec.guid);

        final id = await _upsert(rec, resolve);
        if (id != null) {
          idByGuid[rec.guid] = id;
          live[rec.guid] = _Live(rec.entityType, id, rec.updatedAt);
          applied++;
        } else {
          skipped++;
        }
      }

      for (final rec in winners) {
        if (rec.deleted || rec.entityType != SyncEntityType.staticIp) continue;
        final id = idByGuid[rec.guid];
        final domainId = resolve(rec.data['domainGuid'] as String?);
        if (id == null || domainId == null) continue;
        await (repo.db.update(repo.db.staticIps)..where((t) => t.id.equals(id))).write(
          StaticIpsCompanion(domainId: Value(domainId)),
        );
      }
    });

    return SyncApplyResult(applied: applied, skipped: skipped, deleted: deleted);
  }

  Future<void> _rawDelete(String type, int id) async {
    final db = repo.db;
    switch (type) {
      case SyncEntityType.creditCard:
        await (db.delete(db.creditCards)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.staticIp:
        await (db.delete(db.staticIps)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.server:
        final apps = await (db.select(db.deployedApps)
              ..where((t) => t.serverId.equals(id)))
            .get();
        for (final a in apps) {
          await repo.recordTombstone(a.guid, SyncEntityType.deployedApp);
        }
        await (db.delete(db.servers)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.deployedApp:
        await (db.delete(db.deployedApps)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.domain:
        await (db.delete(db.domains)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.claudeTeam:
        await (db.delete(db.claudeTeams)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.subscription:
        await (db.delete(db.subscriptions)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.ledgerEntry:
        await (db.delete(db.ledgerEntries)..where((t) => t.id.equals(id))).go();
      case SyncEntityType.ledgerCategory:
        await (db.delete(db.ledgerCategoriesTable)..where((t) => t.id.equals(id))).go();
      default:
        break;
    }
  }

  Future<int?> _upsert(
    SyncRecord rec,
    int? Function(String? guid) resolve,
  ) async {
    final d = rec.data;
    final created = parseUtc(d['createdAt']) ?? rec.updatedAt;
    final isDemo = d['isDemo'] == true;
    final notes = d['notes'] as String? ?? '';

    switch (rec.entityType) {
      case SyncEntityType.creditCard:
        final existing = await _byGuid(repo.db.creditCards, rec.guid);
        if (existing == null) {
          return repo.addCreditCard(
            nickname: d['nickname'] as String? ?? '未命名卡',
            fullNumber: d['fullNumber'] as String?,
            lastFour: d['lastFour'] as String?,
            brand: CardBrand.fromName(d['brand'] as String?),
            expiryMonth: _asInt(d['expiryMonth']),
            expiryYear: _asInt(d['expiryYear']),
            notes: notes,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateCreditCard(
          id: existing,
          nickname: d['nickname'] as String? ?? '未命名卡',
          fullNumber: d['fullNumber'] as String?,
          lastFour: d['lastFour'] as String?,
          brand: CardBrand.fromName(d['brand'] as String?),
          expiryMonth: _asInt(d['expiryMonth']),
          expiryYear: _asInt(d['expiryYear']),
          notes: notes,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.server:
        final existing = await _byGuid(repo.db.servers, rec.guid);
        if (existing == null) {
          return repo.addServer(
            name: d['name'] as String? ?? '未命名服务器',
            provider: d['provider'] as String? ?? '',
            primaryIp: d['primaryIp'] as String? ?? '',
            region: d['region'] as String? ?? '',
            specs: d['specs'] as String? ?? '',
            panelUrl: d['panelUrl'] as String?,
            openedOn: d['openedOn'] as String?,
            expiryDate: d['expiryDate'] as String?,
            fee: _asDouble(d['fee']),
            currency: MoneyCurrency.fromCode(d['currency'] as String?),
            billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
            notes: notes,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateServer(
          id: existing,
          name: d['name'] as String? ?? '未命名服务器',
          provider: d['provider'] as String? ?? '',
          primaryIp: d['primaryIp'] as String? ?? '',
          region: d['region'] as String? ?? '',
          specs: d['specs'] as String? ?? '',
          panelUrl: d['panelUrl'] as String?,
          openedOn: d['openedOn'] as String?,
          expiryDate: d['expiryDate'] as String?,
          fee: _asDouble(d['fee']),
          currency: MoneyCurrency.fromCode(d['currency'] as String?),
          billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
          notes: notes,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.staticIp:
        final existing = await _byGuid(repo.db.staticIps, rec.guid);
        final serverId = resolve(d['serverGuid'] as String?);
        if (existing == null) {
          return repo.addStaticIp(
            address: d['address'] as String? ?? '',
            provider: d['provider'] as String? ?? '',
            region: d['region'] as String? ?? '',
            openedOn: d['openedOn'] as String?,
            expiryDate: d['expiryDate'] as String?,
            fee: _asDouble(d['fee']),
            currency: MoneyCurrency.fromCode(d['currency'] as String?),
            billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
            serverId: serverId,
            domainId: resolve(d['domainGuid'] as String?),
            linkedEmail: d['linkedEmail'] as String? ?? '',
            port: parsePort(d['port']),
            username: d['username'] as String? ?? '',
            password: d['password'] as String? ?? '',
            planType: d['planType'] as String? ?? '',
            bandwidth: d['bandwidth'] as String? ?? '',
            protocol: d['protocol'] as String? ?? '',
            notes: notes,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateStaticIp(
          id: existing,
          address: d['address'] as String? ?? '',
          provider: d['provider'] as String? ?? '',
          region: d['region'] as String? ?? '',
          openedOn: d['openedOn'] as String?,
          expiryDate: d['expiryDate'] as String?,
          fee: _asDouble(d['fee']),
          currency: MoneyCurrency.fromCode(d['currency'] as String?),
          billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
          serverId: serverId,
          domainId: resolve(d['domainGuid'] as String?),
          linkedEmail: d['linkedEmail'] as String? ?? '',
          port: parsePort(d['port']),
          username: d['username'] as String? ?? '',
          password: d['password'] as String? ?? '',
          planType: d['planType'] as String? ?? '',
          bandwidth: d['bandwidth'] as String? ?? '',
          protocol: d['protocol'] as String? ?? '',
          notes: notes,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.domain:
        final existing = await _byGuid(repo.db.domains, rec.guid);
        if (existing == null) {
          return repo.addDomain(
            name: d['name'] as String? ?? '',
            registrar: d['registrar'] as String? ?? '',
            openedOn: d['openedOn'] as String?,
            expiryDate: d['expiryDate'] as String?,
            fee: _asDouble(d['fee']),
            currency: MoneyCurrency.fromCode(d['currency'] as String?),
            billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
            creditCardId: resolve(d['creditCardGuid'] as String?),
            staticIpId: resolve(d['staticIpGuid'] as String?),
            nameservers: _asNameservers(d['nameservers']),
            mailInboxUrl: d['mailInboxUrl'] as String?,
            mailboxEmails: _asMailboxes(d['mailboxEmails']),
            mailNotes: d['mailNotes'] as String? ?? '',
            registryStatus: d['registryStatus'] as String? ?? '',
            mailboxInvites: d.containsKey('mailboxInvites')
                ? inviteMapFromDynamic(d['mailboxInvites'])
                : null,
            notes: notes,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateDomain(
          id: existing,
          name: d['name'] as String? ?? '',
          registrar: d['registrar'] as String? ?? '',
          openedOn: d['openedOn'] as String?,
          expiryDate: d['expiryDate'] as String?,
          fee: _asDouble(d['fee']),
          currency: MoneyCurrency.fromCode(d['currency'] as String?),
          billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
          creditCardId: resolve(d['creditCardGuid'] as String?),
          staticIpId: resolve(d['staticIpGuid'] as String?),
          nameservers: _asNameservers(d['nameservers']),
          mailInboxUrl: d['mailInboxUrl'] as String? ?? '',
          mailboxEmails: _asMailboxes(d['mailboxEmails']),
          mailNotes: d['mailNotes'] as String? ?? '',
          registryStatus: d['registryStatus'] as String? ?? '',
          mailboxInvites: d.containsKey('mailboxInvites')
              ? inviteMapFromDynamic(d['mailboxInvites'])
              : null,
          notes: notes,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.deployedApp:
        final serverId = resolve(d['serverGuid'] as String?);
        if (serverId == null) return null;
        final existing = await _byGuid(repo.db.deployedApps, rec.guid);
        if (existing == null) {
          return repo.addDeployedApp(
            serverId: serverId,
            name: d['name'] as String? ?? '',
            url: d['url'] as String?,
            description: d['description'] as String? ?? '',
            expiryDate: d['expiryDate'] as String?,
            fee: _asDouble(d['fee']),
            currency: d['currency'] == null
                ? null
                : MoneyCurrency.fromCode(d['currency'] as String?),
            billingCycle: d['billingCycle'] == null
                ? null
                : BillingCycle.fromName(d['billingCycle'] as String?),
            notes: notes,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateDeployedApp(
          id: existing,
          serverId: serverId,
          name: d['name'] as String? ?? '',
          url: d['url'] as String?,
          description: d['description'] as String? ?? '',
          expiryDate: d['expiryDate'] as String?,
          fee: _asDouble(d['fee']),
          currency: d['currency'] == null
              ? null
              : MoneyCurrency.fromCode(d['currency'] as String?),
          billingCycle: d['billingCycle'] == null
              ? null
              : BillingCycle.fromName(d['billingCycle'] as String?),
          notes: notes,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.claudeTeam:
        final existing = await _byGuid(repo.db.claudeTeams, rec.guid);
        final hasEmails = d.containsKey('seatEmails');
        final emails = hasEmails ? _emailsOf(d['seatEmails']) : null;
        final seatInvitedAt = d.containsKey('seatInvitedAt')
            ? inviteMapFromDynamic(d['seatInvitedAt'])
            : null;
        final notedMemberInvites = d.containsKey('notedMemberInvites')
            ? inviteMapFromDynamic(d['notedMemberInvites'])
            : null;
        final updateInvitedAt = d.containsKey('invitedAt');
        if (existing == null) {
          return repo.addClaudeTeam(
            account: d['account'] as String? ?? '',
            seatCount: _asInt(d['seatCount']) ?? 1,
            seatEmails: emails,
            creditCardId: resolve(d['creditCardGuid'] as String?),
            cardNumberOverride: d['cardNumberOverride'] as String?,
            openedOn: d['openedOn'] as String?,
            domainId: resolve(d['domainGuid'] as String?),
            staticIpId: resolve(d['staticIpGuid'] as String?),
            fee: _asDouble(d['fee']),
            currency: MoneyCurrency.fromCode(d['currency'] as String?),
            expiryDate: d['expiryDate'] as String?,
            billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
            notes: notes,
            status: TeamStatus.fromName(d['status'] as String?),
            isJoinedSeat: d['isJoinedSeat'] == true,
            workspaceName: d['workspaceName'] as String? ?? '',
            premiumSeatCount: _asInt(d['premiumSeatCount']) ?? 0,
            standardSeatCount: _asInt(d['standardSeatCount']) ?? 0,
            seatInvitedAt: seatInvitedAt,
            invitedAt: updateInvitedAt ? canonicalInviteDate(d['invitedAt']) : null,
            notedMemberInvites: notedMemberInvites,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateClaudeTeam(
          id: existing,
          account: d['account'] as String? ?? '',
          seatCount: _asInt(d['seatCount']) ?? 1,
          seatEmails: emails,
          creditCardId: resolve(d['creditCardGuid'] as String?),
          cardNumberOverride: d['cardNumberOverride'] as String?,
          openedOn: d['openedOn'] as String?,
          domainId: resolve(d['domainGuid'] as String?),
          staticIpId: resolve(d['staticIpGuid'] as String?),
          fee: _asDouble(d['fee']),
          currency: MoneyCurrency.fromCode(d['currency'] as String?),
          expiryDate: d['expiryDate'] as String?,
          billingCycle: BillingCycle.fromName(d['billingCycle'] as String?),
          notes: notes,
          status: TeamStatus.fromName(d['status'] as String?),
          isJoinedSeat: d.containsKey('isJoinedSeat') ? d['isJoinedSeat'] == true : null,
          workspaceName: d['workspaceName'] as String?,
          premiumSeatCount: _asInt(d['premiumSeatCount']),
          standardSeatCount: _asInt(d['standardSeatCount']),
          seatInvitedAt: seatInvitedAt,
          invitedAt: updateInvitedAt ? canonicalInviteDate(d['invitedAt']) : null,
          updateInvitedAt: updateInvitedAt,
          notedMemberInvites: notedMemberInvites,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.ledgerEntry:
        final existing = await _byGuid(repo.db.ledgerEntries, rec.guid);
        final linkedType = ResourceType.fromName(d['linkedType'] as String?);
        if (existing == null) {
          return repo.addLedgerEntry(
            type: LedgerType.fromName(d['type'] as String?),
            amount: _asDouble(d['amount']) ?? 0,
            currency: MoneyCurrency.fromCode(d['currency'] as String?),
            date: d['date'] as String? ?? '',
            category: d['category'] as String? ?? '',
            linkedType: linkedType,
            linkedId: resolve(d['linkedGuid'] as String?),
            notes: notes,
            autoGenerated: d['autoGenerated'] == true,
            cadence: LedgerCadence.fromName(d['cadence'] as String?),
            isEstimate: d['isEstimate'] == true,
            isDemo: isDemo,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateLedgerEntry(
          id: existing,
          type: LedgerType.fromName(d['type'] as String?),
          amount: _asDouble(d['amount']) ?? 0,
          currency: MoneyCurrency.fromCode(d['currency'] as String?),
          date: d['date'] as String? ?? '',
          category: d['category'] as String? ?? '',
          linkedType: linkedType,
          linkedId: resolve(d['linkedGuid'] as String?),
          notes: notes,
          cadence: LedgerCadence.fromName(d['cadence'] as String?),
          isEstimate: d['isEstimate'] == true,
          updatedAt: rec.updatedAt,
        );
        return existing;

      case SyncEntityType.ledgerCategory:
        final existing = await _byGuid(repo.db.ledgerCategoriesTable, rec.guid);
        if (existing == null) {
          return repo.addLedgerCategory(
            name: d['name'] as String? ?? '',
            appliesTo: CategoryApplies.fromName(d['appliesTo'] as String?),
            isPreset: d['isPreset'] == true,
            isDisabled: d['isDisabled'] == true,
            sortOrder: _asInt(d['sortOrder']) ?? 200,
            guid: rec.guid,
            createdAt: created,
            updatedAt: rec.updatedAt,
          );
        }
        await repo.updateLedgerCategory(
          id: existing,
          name: d['name'] as String?,
          appliesTo: d['appliesTo'] == null
              ? null
              : CategoryApplies.fromName(d['appliesTo'] as String?),
          isDisabled: d['isDisabled'] as bool?,
          sortOrder: _asInt(d['sortOrder']),
          updatedAt: rec.updatedAt,
        );
        return existing;
    }
    return null;
  }

  Future<int?> _byGuid(dynamic table, String guid) async {
    final name = table.actualTableName as String;
    final rows = await repo.db.customSelect(
      'SELECT id FROM $name WHERE guid = ?',
      variables: [Variable<String>(guid)],
    ).get();
    if (rows.isEmpty) return null;
    return rows.first.read<int>('id');
  }
}

class _Live {
  const _Live(this.type, this.id, this.updatedAt);
  final String type;
  final int id;
  final DateTime updatedAt;
}

int? _asInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v');
}

double? _asDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse('$v');
}

List<String> _emailsOf(dynamic raw) {
  if (raw is List) {
    return [for (final e in raw) (e == null ? '' : '$e').trim()];
  }
  if (raw is String) return decodeSeatEmails(raw);
  return const [];
}

List<String> _asNameservers(dynamic raw) {
  if (raw is List) {
    return [for (final e in raw) if ('$e'.trim().isNotEmpty) '$e'.trim()];
  }
  if (raw is String) return decodeNameservers(raw);
  return const [];
}

List<DomainMailboxEntry> _asMailboxes(dynamic raw) {
  if (raw is String) return decodeMailboxEmails(raw);
  if (raw is! List) return const [];
  return decodeMailboxEmails(jsonEncode(raw));
}

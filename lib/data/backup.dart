import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/clock.dart';
import '../core/enums.dart';
import '../core/mailboxes.dart';
import '../core/members.dart';
import '../core/seats.dart';
import 'app_database.dart';
import 'repository.dart';

const backupFormatVersion = 4;
const backupAppId = 'renewal_steward';

Map<String, dynamic> snapshotToJson(InventorySnapshot snap, {DateTime? exportedAt}) {
  return {
    'version': backupFormatVersion,
    'app': backupAppId,
    'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
    'creditCards': snap.cards.map(_card).toList(),
    'staticIps': snap.ips.map(_ip).toList(),
    'servers': snap.servers.map(_server).toList(),
    'deployedApps': snap.apps.map(_app).toList(),
    'domains': snap.domains.map(_domain).toList(),
    'claudeTeams': snap.teams.map(_team).toList(),
    'subscriptions': snap.subscriptions.map(_subscription).toList(),
    'ledgerEntries': snap.ledger.map(_ledger).toList(),
    'ledgerCategories': snap.categories.map(_category).toList(),
  };
}

String encodeBackup(InventorySnapshot snap, {DateTime? exportedAt}) {
  return const JsonEncoder.withIndent('  ').convert(
    snapshotToJson(snap, exportedAt: exportedAt),
  );
}

Map<String, dynamic> decodeBackup(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('备份文件格式不正确。');
  }
  return decoded.cast<String, dynamic>();
}

/// Import a previously exported JSON document.
///
/// [replace] wipes existing records first and restores original ids.
/// Otherwise records are appended with new ids and foreign keys remapped.
Future<int> importBackup(
  StewardRepository repo,
  Map<String, dynamic> doc, {
  required bool replace,
}) async {
  if (doc['app'] != null && doc['app'] != backupAppId) {
    throw FormatException('这不是续费管家的备份文件（app=${doc['app']}）。');
  }
  final version = doc['version'];
  if (version is int && version > backupFormatVersion) {
    throw FormatException('备份版本 $version 比当前应用更新，请先升级应用。');
  }

  final cards = _asMaps(doc['creditCards']);
  final ips = _asMaps(doc['staticIps']);
  final servers = _asMaps(doc['servers']);
  final apps = _asMaps(doc['deployedApps']);
  final domains = _asMaps(doc['domains']);
  final teams = _asMaps(doc['claudeTeams']);
  final subscriptions = _asMaps(doc['subscriptions']);
  final ledger = _asMaps(doc['ledgerEntries']);
  final categories = _asMaps(doc['ledgerCategories']);

  return repo.db.transaction(() async {
    if (replace) {
      await repo.clearAll();
      await repo.db.seedLedgerCategories();
    }

    final cardMap = <int, int>{};
    for (final r in cards) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addCreditCard(
        id: replace ? oldId : null,
        nickname: r['nickname'] as String? ?? '未命名卡',
        fullNumber: r['fullNumber'] as String?,
        lastFour: r['lastFour'] as String?,
        brand: CardBrand.fromName(r['brand'] as String?),
        expiryMonth: _asInt(r['expiryMonth']),
        expiryYear: _asInt(r['expiryYear']),
        notes: r['notes'] as String? ?? '',
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) cardMap[oldId] = newId;
    }

    // Servers first so IPs can bind to them.
    final serverMap = <int, int>{};
    for (final r in servers) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addServer(
        id: replace ? oldId : null,
        name: r['name'] as String? ?? '未命名服务器',
        provider: r['provider'] as String? ?? '',
        primaryIp: r['primaryIp'] as String? ?? '',
        region: r['region'] as String? ?? '',
        specs: r['specs'] as String? ?? '',
        panelUrl: r['panelUrl'] as String?,
        openedOn: r['openedOn'] as String?,
        expiryDate: r['expiryDate'] as String?,
        fee: _asDouble(r['fee']),
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        billingCycle: BillingCycle.fromName(r['billingCycle'] as String?),
        notes: r['notes'] as String? ?? '',
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) serverMap[oldId] = newId;
    }

    final ipMap = <int, int>{};
    for (final r in ips) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addStaticIp(
        id: replace ? oldId : null,
        address: r['address'] as String? ?? '',
        provider: r['provider'] as String? ?? '',
        region: r['region'] as String? ?? '',
        openedOn: r['openedOn'] as String?,
        expiryDate: r['expiryDate'] as String?,
        fee: _asDouble(r['fee']),
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        billingCycle: BillingCycle.fromName(r['billingCycle'] as String?),
        serverId: _remap(_asInt(r['serverId']), serverMap, replace),
        port: _asInt(r['port']),
        username: r['username'] as String? ?? '',
        password: r['password'] as String? ?? '',
        linkedEmail: r['linkedEmail'] as String? ?? '',
        planType: r['planType'] as String? ?? '',
        bandwidth: r['bandwidth'] as String? ?? '',
        protocol: r['protocol'] as String? ?? '',
        notes: r['notes'] as String? ?? '',
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) ipMap[oldId] = newId;
    }

    final domainMap = <int, int>{};
    for (final r in domains) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addDomain(
        id: replace ? oldId : null,
        name: r['name'] as String? ?? '',
        registrar: r['registrar'] as String? ?? '',
        openedOn: r['openedOn'] as String?,
        expiryDate: r['expiryDate'] as String?,
        fee: _asDouble(r['fee']),
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        billingCycle: BillingCycle.fromName(r['billingCycle'] as String?),
        creditCardId: _remap(_asInt(r['creditCardId']), cardMap, replace),
        staticIpId: _remap(_asInt(r['staticIpId']), ipMap, replace),
        nameservers: _asStringList(r['nameservers']),
        mailInboxUrl: r['mailInboxUrl'] as String?,
        mailboxEmails: _asMailboxes(r['mailboxEmails']),
        mailNotes: r['mailNotes'] as String? ?? '',
        registryStatus: r['registryStatus'] as String? ?? '',
        mailboxInvites: inviteMapFromDynamic(r['mailboxInvites']),
        notes: r['notes'] as String? ?? '',
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) domainMap[oldId] = newId;
    }

    for (final r in ips) {
      final oldIpId = _asInt(r['id']);
      final domainId = _remap(_asInt(r['domainId']), domainMap, replace);
      if (oldIpId == null || domainId == null) continue;
      final newIpId = replace ? oldIpId : ipMap[oldIpId];
      if (newIpId == null) continue;
      await (repo.db.update(repo.db.staticIps)..where((t) => t.id.equals(newIpId))).write(
        StaticIpsCompanion(domainId: Value(domainId)),
      );
    }

    for (final r in apps) {
      final sid = _remap(_asInt(r['serverId']), serverMap, replace);
      if (sid == null) continue;
      await repo.addDeployedApp(
        id: replace ? _asInt(r['id']) : null,
        serverId: sid,
        name: r['name'] as String? ?? '',
        url: r['url'] as String?,
        description: r['description'] as String? ?? '',
        expiryDate: r['expiryDate'] as String?,
        fee: _asDouble(r['fee']),
        currency: r['currency'] == null
            ? null
            : MoneyCurrency.fromCode(r['currency'] as String),
        billingCycle: r['billingCycle'] == null
            ? null
            : BillingCycle.fromName(r['billingCycle'] as String),
        notes: r['notes'] as String? ?? '',
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
    }

    final teamMap = <int, int>{};
    for (final r in teams) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addClaudeTeam(
        id: replace ? oldId : null,
        account: r['account'] as String? ?? '',
        seatCount: _asInt(r['seatCount']) ?? 1,
        seatEmails: _asEmails(r['seatEmails']),
        creditCardId: _remap(_asInt(r['creditCardId']), cardMap, replace),
        cardNumberOverride: r['cardNumberOverride'] as String?,
        openedOn: r['openedOn'] as String?,
        domainId: _remap(_asInt(r['domainId']), domainMap, replace),
        staticIpId: _remap(_asInt(r['staticIpId']), ipMap, replace),
        fee: _asDouble(r['fee']),
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        expiryDate: r['expiryDate'] as String?,
        billingCycle: BillingCycle.fromName(r['billingCycle'] as String?),
        notes: r['notes'] as String? ?? '',
        status: TeamStatus.fromName(r['status'] as String?),
        isJoinedSeat: r['isJoinedSeat'] == true,
        workspaceName: r['workspaceName'] as String? ?? '',
        premiumSeatCount: _asInt(r['premiumSeatCount']) ?? 0,
        standardSeatCount: _asInt(r['standardSeatCount']) ?? 0,
        seatInvitedAt: inviteMapFromDynamic(r['seatInvitedAt']),
        invitedAt: canonicalInviteDate(r['invitedAt']),
        notedMemberInvites: inviteMapFromDynamic(r['notedMemberInvites']),
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) teamMap[oldId] = newId;
    }

    final subscriptionMap = <int, int>{};
    for (final r in subscriptions) {
      final oldId = _asInt(r['id']);
      final newId = await repo.addSubscription(
        id: replace ? oldId : null,
        name: r['name'] as String? ?? '未命名订阅',
        account: r['account'] as String? ?? '',
        creditCardId: _remap(_asInt(r['creditCardId']), cardMap, replace),
        fee: _asDouble(r['fee']),
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        billingCycle: r['billingCycle'] == null ? BillingCycle.monthly : BillingCycle.fromName(r['billingCycle'] as String?),
        expiryDate: r['expiryDate'] as String?,
        notes: r['notes'] as String? ?? '',
        status: TeamStatus.fromName(r['status'] as String?),
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
      if (oldId != null) subscriptionMap[oldId] = newId;
    }

    for (final r in ledger) {
      final linkedType = ResourceType.fromName(r['linkedType'] as String?);
      int? linkedId = _asInt(r['linkedId']);
      if (linkedType != null && linkedId != null && !replace) {
        final map = switch (linkedType) {
          ResourceType.creditCard => cardMap,
          ResourceType.domain => domainMap,
          ResourceType.staticIp => ipMap,
          ResourceType.server => serverMap,
          ResourceType.claudeTeam => teamMap,
          ResourceType.subscription => subscriptionMap,
          ResourceType.deployedApp => <int, int>{},
        };
        if (linkedType == ResourceType.deployedApp) {
          // Deployed apps were appended without id map; skip link on merge.
          linkedId = null;
        } else {
          linkedId = map[linkedId];
        }
      }
      await repo.addLedgerEntry(
        id: replace ? _asInt(r['id']) : null,
        type: LedgerType.fromName(r['type'] as String?),
        amount: _asDouble(r['amount']) ?? 0,
        currency: MoneyCurrency.fromCode(r['currency'] as String?),
        date: r['date'] as String? ?? '',
        category: r['category'] as String? ?? '',
        linkedType: linkedType,
        linkedId: linkedId,
        notes: r['notes'] as String? ?? '',
        autoGenerated: r['autoGenerated'] == true,
        cadence: LedgerCadence.fromName(r['cadence'] as String?),
        isEstimate: r['isEstimate'] == true,
        isDemo: r['isDemo'] == true,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
        guid: replace ? r['guid'] as String? : null,
      );
    }

    for (final r in categories) {
      if (r['isPreset'] == true) continue;
      await repo.addLedgerCategory(
        id: replace ? _asInt(r['id']) : null,
        name: r['name'] as String? ?? '',
        appliesTo: CategoryApplies.fromName(r['appliesTo'] as String?),
        isPreset: false,
        isDisabled: r['isDisabled'] == true,
        sortOrder: _asInt(r['sortOrder']) ?? 200,
        guid: replace ? r['guid'] as String? : null,
        createdAt: _asDateTime(r['createdAt']),
        updatedAt: _asDateTime(r['updatedAt']),
      );
    }

    return cards.length +
        ips.length +
        servers.length +
        apps.length +
        domains.length +
        teams.length +
        subscriptions.length +
        categories.length +
        ledger.length;
  });
}

List<Map<String, dynamic>> _asMaps(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .toList();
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

DateTime? _asDateTime(dynamic v) {
  if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
  return null;
}

int? _remap(int? oldId, Map<int, int> map, bool replace) {
  if (oldId == null) return null;
  if (replace) return oldId;
  return map[oldId];
}

Map<String, dynamic> _card(CreditCard e) => {
  'id': e.id,
  'guid': e.guid,
  'nickname': e.nickname,
  'lastFour': e.lastFour,
  'fullNumber': e.fullNumber,
  'brand': e.brand,
  'expiryMonth': e.expiryMonth,
  'expiryYear': e.expiryYear,
  'notes': e.notes,
  'isDemo': e.isDemo,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _ip(StaticIp e) => {
  'id': e.id,
  'guid': e.guid,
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
  'serverId': e.serverId,
  'domainId': e.domainId,
  'linkedEmail': e.linkedEmail,
  'planType': e.planType,
  'bandwidth': e.bandwidth,
  'protocol': e.protocol,
  'notes': e.notes,
  'isDemo': e.isDemo,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _server(Server e) => {
  'id': e.id,
  'guid': e.guid,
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
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _app(DeployedApp e) => {
  'id': e.id,
  'guid': e.guid,
  'serverId': e.serverId,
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
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _domain(Domain e) => {
  'id': e.id,
  'guid': e.guid,
  'name': e.name,
  'registrar': e.registrar,
  'openedOn': e.openedOn,
  'expiryDate': e.expiryDate,
  'fee': e.fee,
  'currency': e.currency,
  'billingCycle': e.billingCycle,
  'creditCardId': e.creditCardId,
  'staticIpId': e.staticIpId,
  'nameservers': decodeNameservers(e.nameservers),
  'mailInboxUrl': e.mailInboxUrl,
  'mailboxEmails': [for (final m in decodeMailboxEmails(e.mailboxEmails)) m.toJson()],
  'mailNotes': e.mailNotes,
  'registryStatus': e.registryStatus,
  'mailboxInvites': decodeInviteMap(e.mailboxInvites),
  'notes': e.notes,
  'isDemo': e.isDemo,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _team(ClaudeTeam e) => {
  'id': e.id,
  'guid': e.guid,
  'account': e.account,
  'seatCount': e.seatCount,
  'seatEmails': decodeSeatEmails(e.seatEmails),
  'creditCardId': e.creditCardId,
  'cardNumberOverride': e.cardNumberOverride,
  'openedOn': e.openedOn,
  'domainId': e.domainId,
  'staticIpId': e.staticIpId,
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
  'updatedAt': toUtcIso(e.updatedAt),
};


Map<String, dynamic> _subscription(Subscription e) => {
  'id': e.id,
  'guid': e.guid,
  'name': e.name,
  'account': e.account,
  'creditCardId': e.creditCardId,
  'fee': e.fee,
  'currency': e.currency,
  'billingCycle': e.billingCycle,
  'expiryDate': e.expiryDate,
  'notes': e.notes,
  'status': e.status,
  'isDemo': e.isDemo,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _ledger(LedgerEntry e) => {
  'id': e.id,
  'guid': e.guid,
  'type': e.type,
  'amount': e.amount,
  'currency': e.currency,
  'date': e.date,
  'category': e.category,
  'linkedType': e.linkedType,
  'linkedId': e.linkedId,
  'notes': e.notes,
  'autoGenerated': e.autoGenerated,
  'cadence': e.cadence,
  'isEstimate': e.isEstimate,
  'isDemo': e.isDemo,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};

Map<String, dynamic> _category(LedgerCategory e) => {
  'id': e.id,
  'guid': e.guid,
  'name': e.name,
  'appliesTo': e.appliesTo,
  'isPreset': e.isPreset,
  'isDisabled': e.isDisabled,
  'sortOrder': e.sortOrder,
  'createdAt': toUtcIso(e.createdAt),
  'updatedAt': toUtcIso(e.updatedAt),
};


List<String> _asEmails(dynamic raw) {
  if (raw is List) {
    return [for (final e in raw) (e == null ? '' : '$e').trim()];
  }
  if (raw is String) return decodeSeatEmails(raw);
  return const [];
}

List<String> _asStringList(dynamic raw) {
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

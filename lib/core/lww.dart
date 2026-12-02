import 'clock.dart';

/// Last-write-wins 冲突策略（按 updatedAt UTC 比较）。
///
/// - 较新的一方获胜。
/// - 时间戳相同（含都缺省）时，**服务器获胜**，保证多次同步结果确定。
/// - 删除也参与比较：tombstone 的 deletedAt 作为它的更新时间。
enum LwwWinner { incoming, existing, equalExisting }

LwwWinner lwwCompare({
  required DateTime? incomingUpdatedAt,
  required DateTime? existingUpdatedAt,
}) {
  final a = incomingUpdatedAt?.toUtc();
  final b = existingUpdatedAt?.toUtc();
  if (a == null && b == null) return LwwWinner.equalExisting;
  if (a == null) return LwwWinner.existing;
  if (b == null) return LwwWinner.incoming;
  final cmp = a.compareTo(b);
  if (cmp > 0) return LwwWinner.incoming;
  return LwwWinner.equalExisting; // cmp <= 0：已有记录获胜（含平局）
}

bool incomingWins({
  required DateTime? incomingUpdatedAt,
  required DateTime? existingUpdatedAt,
}) {
  return lwwCompare(
        incomingUpdatedAt: incomingUpdatedAt,
        existingUpdatedAt: existingUpdatedAt,
      ) ==
      LwwWinner.incoming;
}

/// 同步记录（活数据或墓碑）。
class SyncRecord {
  const SyncRecord({
    required this.guid,
    required this.entityType,
    required this.updatedAt,
    this.deleted = false,
    this.data = const {},
  });

  final String guid;
  final String entityType;
  final DateTime updatedAt;
  final bool deleted;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
        'guid': guid,
        'entityType': entityType,
        'updatedAt': toUtcIso(updatedAt),
        'deleted': deleted,
        'data': data,
      };

  factory SyncRecord.fromJson(Map<String, dynamic> json) {
    final updated = parseUtc(json['updatedAt']) ??
        parseUtc(json['deletedAt']) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return SyncRecord(
      guid: '${json['guid'] ?? ''}',
      entityType: '${json['entityType'] ?? ''}',
      updatedAt: updated,
      deleted: json['deleted'] == true,
      data: json['data'] is Map
          ? Map<String, dynamic>.from(json['data'] as Map)
          : const {},
    );
  }
}

/// 已知实体类型（与 API、备份字段对应）。
class SyncEntityType {
  static const creditCard = 'creditCard';
  static const staticIp = 'staticIp';
  static const server = 'server';
  static const deployedApp = 'deployedApp';
  static const domain = 'domain';
  static const claudeTeam = 'claudeTeam';
  static const subscription = 'subscription';
  static const ledgerEntry = 'ledgerEntry';
  static const ledgerCategory = 'ledgerCategory';

  static const all = [
    creditCard,
    staticIp,
    server,
    deployedApp,
    domain,
    claudeTeam,
    subscription,
    ledgerCategory,
    ledgerEntry,
  ];
}

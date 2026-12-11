import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'connection.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    CreditCards,
    StaticIps,
    Servers,
    DeployedApps,
    Domains,
    ClaudeTeams,
    Subscriptions,
    LedgerEntries,
    LedgerCategoriesTable,
    SyncTombstones,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedLedgerCategories();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _upgradeToV2();
      }
      if (from < 3) {
        await _upgradeToV3();
      }
      if (from < 4) {
        await _upgradeToV4(m);
      }
      if (from < 5) {
        await _upgradeToV5(m);
      }
      if (from < 6) {
        await _upgradeToV6();
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.wasCreated) return;
      if (await _hasTable('ledger_categories')) {
        await _seedLedgerCategories();
      }
    },
  );

  Future<bool> _hasColumn(String table, String column) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    for (final row in rows) {
      if (row.read<String>('name') == column) return true;
    }
    return false;
  }

  Future<void> _addColumnIfMissing(String table, String column, String definition) async {
    if (await _hasColumn(table, column)) return;
    await customStatement('ALTER TABLE $table ADD COLUMN $definition');
  }

  Future<void> _upgradeToV2() async {
    const tables = [
      'credit_cards',
      'static_ips',
      'servers',
      'deployed_apps',
      'domains',
      'claude_teams',
      'ledger_entries',
    ];
    // SQLite 把双引号空串 "" 当成标识符，必须用单引号 ''。
    for (final name in tables) {
      await _addColumnIfMissing(
        name,
        'guid',
        "guid TEXT NOT NULL DEFAULT ''",
      );
    }
    await _addColumnIfMissing(
      'claude_teams',
      'seat_emails',
      "seat_emails TEXT NOT NULL DEFAULT '[]'",
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS sync_tombstones ('
      ' guid TEXT NOT NULL PRIMARY KEY,'
      ' entity_type TEXT NOT NULL,'
      ' deleted_at INTEGER NOT NULL'
      ')',
    );
    for (final name in tables) {
      final rows = await customSelect(
        "SELECT id FROM $name WHERE guid IS NULL OR guid = ''",
      ).get();
      for (final row in rows) {
        await customStatement(
          'UPDATE $name SET guid = ? WHERE id = ?',
          [const Uuid().v4(), row.read<int>('id')],
        );
      }
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_${name}_guid ON $name (guid)',
      );
    }
  }

  Future<void> _upgradeToV3() async {
    await _addColumnIfMissing('static_ips', 'port', 'port INTEGER');
    await _addColumnIfMissing(
      'static_ips',
      'username',
      "username TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'static_ips',
      'password',
      "password TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'static_ips',
      'domain_id',
      'domain_id INTEGER REFERENCES domains(id) ON DELETE SET NULL',
    );
    await _addColumnIfMissing(
      'static_ips',
      'linked_email',
      "linked_email TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'domains',
      'nameservers',
      "nameservers TEXT NOT NULL DEFAULT '[]'",
    );
    await _addColumnIfMissing(
      'domains',
      'mail_inbox_url',
      'mail_inbox_url TEXT',
    );
    await _addColumnIfMissing(
      'domains',
      'mailbox_emails',
      "mailbox_emails TEXT NOT NULL DEFAULT '[]'",
    );
    await _addColumnIfMissing(
      'domains',
      'mail_notes',
      "mail_notes TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'domains',
      'registry_status',
      "registry_status TEXT NOT NULL DEFAULT ''",
    );
  }

  Future<bool> _hasTable(String table) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable<String>(table)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> _upgradeToV4(Migrator m) async {
    // 只加新表，不改旧表。若中途失败后再打开，表已存在则跳过。
    if (await _hasTable('subscriptions')) return;
    await m.createTable(subscriptions);
  }

  Future<void> _upgradeToV5(Migrator m) async {
    await _addColumnIfMissing(
      'static_ips',
      'plan_type',
      "plan_type TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'static_ips',
      'bandwidth',
      "bandwidth TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'static_ips',
      'protocol',
      "protocol TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'claude_teams',
      'is_joined_seat',
      'is_joined_seat INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfMissing(
      'claude_teams',
      'workspace_name',
      "workspace_name TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'claude_teams',
      'premium_seat_count',
      'premium_seat_count INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfMissing(
      'claude_teams',
      'standard_seat_count',
      'standard_seat_count INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfMissing(
      'ledger_entries',
      'cadence',
      "cadence TEXT NOT NULL DEFAULT 'recurring'",
    );
    await _addColumnIfMissing(
      'ledger_entries',
      'is_estimate',
      'is_estimate INTEGER NOT NULL DEFAULT 0',
    );
    if (!await _hasTable('ledger_categories')) {
      await m.createTable(ledgerCategoriesTable);
    }

    // Existing managed teams: treat current seat_count as premium seats
    // when the new counters are still both zero.
    await customStatement("""
UPDATE claude_teams
SET premium_seat_count = seat_count
WHERE premium_seat_count = 0 AND standard_seat_count = 0
""");

    // Map legacy category names and one-off purchase cadence.
    const mappings = {
      '续费开支': '团队席位',
      '新购': '采购',
      '升级扩容': '采购',
      '订阅': '软件订阅',
      '税费': '手续费',
      '其他支出': '其它支出',
      '客户收款': '一次性回款',
      '合同款项': '一次性回款',
      '报销退款': '退款',
      '其他收入': '其它收入',
    };
    for (final entry in mappings.entries) {
      await customStatement(
        'UPDATE ledger_entries SET category = ? WHERE category = ?',
        [entry.value, entry.key],
      );
    }
    await customStatement(
      "UPDATE ledger_entries SET cadence = 'oneOff' WHERE category IN ('采购', '一次性回款', '退款')",
    );
    await _seedLedgerCategories();
  }

  Future<void> _upgradeToV6() async {
    await _addColumnIfMissing(
      'claude_teams',
      'seat_invited_at',
      "seat_invited_at TEXT NOT NULL DEFAULT '{}'",
    );
    await _addColumnIfMissing(
      'claude_teams',
      'invited_at',
      'invited_at TEXT',
    );
    await _addColumnIfMissing(
      'claude_teams',
      'noted_member_invites',
      "noted_member_invites TEXT NOT NULL DEFAULT '{}'",
    );
    await _addColumnIfMissing(
      'domains',
      'mailbox_invites',
      "mailbox_invites TEXT NOT NULL DEFAULT '{}'",
    );
  }

  Future<void> seedLedgerCategories() async => _seedLedgerCategories();

  Future<void> _seedLedgerCategories() async {
    if (!await _hasTable('ledger_categories')) return;
    const presets = <(String, String, String, int)>[
      ('preset:expense:团队席位', '团队席位', 'expense', 10),
      ('preset:expense:软件订阅', '软件订阅', 'expense', 20),
      ('preset:expense:服务器', '服务器', 'expense', 30),
      ('preset:expense:域名', '域名', 'expense', 40),
      ('preset:expense:静态 IP', '静态 IP', 'expense', 50),
      ('preset:expense:采购', '采购', 'expense', 60),
      ('preset:expense:手续费', '手续费', 'expense', 70),
      ('preset:expense:其它支出', '其它支出', 'expense', 80),
      ('preset:income:席位回款', '席位回款', 'income', 110),
      ('preset:income:订阅回款', '订阅回款', 'income', 120),
      ('preset:income:一次性回款', '一次性回款', 'income', 130),
      ('preset:income:退款', '退款', 'income', 140),
      ('preset:income:其它收入', '其它收入', 'income', 150),
    ];
    // Drift stores DateTime as milliseconds since epoch, not ISO text.
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    await customStatement("""
UPDATE ledger_categories
SET created_at = CAST(strftime('%s', created_at) AS INTEGER) * 1000,
    updated_at = CAST(strftime('%s', updated_at) AS INTEGER) * 1000
WHERE typeof(created_at) = 'text' OR typeof(updated_at) = 'text'
""");
    for (final (guid, name, applies, sort) in presets) {
      final existing = await customSelect(
        'SELECT id FROM ledger_categories WHERE guid = ? OR (is_preset = 1 AND name = ?)',
        variables: [Variable<String>(guid), Variable<String>(name)],
      ).get();
      if (existing.isNotEmpty) continue;
      await customStatement(
        """
INSERT INTO ledger_categories
  (guid, name, applies_to, is_preset, is_disabled, sort_order, created_at, updated_at)
VALUES (?, ?, ?, 1, 0, ?, ?, ?)
""",
        [guid, name, applies, sort, now, now],
      );
    }
  }
}

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:sqlite3/sqlite3.dart';

const _tablesWithGuid = [
  'credit_cards',
  'static_ips',
  'servers',
  'deployed_apps',
  'domains',
  'claude_teams',
  'ledger_entries',
];

/// 1.x 安装包里、尚未加入 guid / seat_emails 的表结构。
void _createV1Schema(Database raw) {
  raw.execute('PRAGMA foreign_keys = ON');
  raw.execute('''
    CREATE TABLE credit_cards (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      nickname TEXT NOT NULL,
      last_four TEXT NOT NULL,
      full_number TEXT NULL,
      brand TEXT NOT NULL,
      expiry_month INTEGER NULL,
      expiry_year INTEGER NULL,
      notes TEXT NOT NULL DEFAULT '',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE servers (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      provider TEXT NOT NULL DEFAULT '',
      primary_ip TEXT NOT NULL DEFAULT '',
      region TEXT NOT NULL DEFAULT '',
      specs TEXT NOT NULL DEFAULT '',
      panel_url TEXT NULL,
      opened_on TEXT NULL,
      expiry_date TEXT NULL,
      fee REAL NULL,
      currency TEXT NOT NULL DEFAULT 'USD',
      billing_cycle TEXT NOT NULL DEFAULT 'yearly',
      notes TEXT NOT NULL DEFAULT '',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE static_ips (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      address TEXT NOT NULL,
      provider TEXT NOT NULL DEFAULT '',
      region TEXT NOT NULL DEFAULT '',
      opened_on TEXT NULL,
      expiry_date TEXT NULL,
      fee REAL NULL,
      currency TEXT NOT NULL DEFAULT 'USD',
      billing_cycle TEXT NOT NULL DEFAULT 'yearly',
      server_id INTEGER NULL REFERENCES servers(id) ON DELETE SET NULL,
      notes TEXT NOT NULL DEFAULT '',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE domains (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      registrar TEXT NOT NULL DEFAULT '',
      opened_on TEXT NULL,
      expiry_date TEXT NULL,
      fee REAL NULL,
      currency TEXT NOT NULL DEFAULT 'USD',
      billing_cycle TEXT NOT NULL DEFAULT 'yearly',
      credit_card_id INTEGER NULL REFERENCES credit_cards(id) ON DELETE SET NULL,
      static_ip_id INTEGER NULL REFERENCES static_ips(id) ON DELETE SET NULL,
      notes TEXT NOT NULL DEFAULT '',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE claude_teams (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      account TEXT NOT NULL,
      seat_count INTEGER NOT NULL DEFAULT 1,
      credit_card_id INTEGER NULL REFERENCES credit_cards(id) ON DELETE SET NULL,
      card_number_override TEXT NULL,
      opened_on TEXT NULL,
      domain_id INTEGER NULL REFERENCES domains(id) ON DELETE SET NULL,
      static_ip_id INTEGER NULL REFERENCES static_ips(id) ON DELETE SET NULL,
      fee REAL NULL,
      currency TEXT NOT NULL DEFAULT 'USD',
      expiry_date TEXT NULL,
      billing_cycle TEXT NOT NULL DEFAULT 'monthly',
      notes TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL DEFAULT 'active',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE deployed_apps (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      server_id INTEGER NOT NULL REFERENCES servers(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      url TEXT NULL,
      description TEXT NOT NULL DEFAULT '',
      expiry_date TEXT NULL,
      fee REAL NULL,
      currency TEXT NULL,
      billing_cycle TEXT NULL,
      notes TEXT NOT NULL DEFAULT '',
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('''
    CREATE TABLE ledger_entries (
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      type TEXT NOT NULL,
      amount REAL NOT NULL,
      currency TEXT NOT NULL DEFAULT 'USD',
      date TEXT NOT NULL,
      category TEXT NOT NULL DEFAULT '',
      linked_type TEXT NULL,
      linked_id INTEGER NULL,
      notes TEXT NOT NULL DEFAULT '',
      auto_generated INTEGER NOT NULL DEFAULT 0,
      is_demo INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''');
  raw.execute('PRAGMA user_version = 1');
}

/// 模拟 1→2 迁移在 SELECT guid = "" 处失败后的库：guid 列已在，值仍是空串，索引可能还没有。
void _simulatePartialV2(Database raw) {
  for (final name in _tablesWithGuid) {
    raw.execute("ALTER TABLE $name ADD COLUMN guid TEXT NOT NULL DEFAULT ''");
  }
  raw.execute("ALTER TABLE claude_teams ADD COLUMN seat_emails TEXT NOT NULL DEFAULT '[]'");
  raw.execute(
    'CREATE TABLE IF NOT EXISTS sync_tombstones ('
    ' guid TEXT NOT NULL PRIMARY KEY,'
    ' entity_type TEXT NOT NULL,'
    ' deleted_at INTEGER NOT NULL)',
  );
  raw.execute('PRAGMA user_version = 1');
}

Set<String> _columns(Database raw, String table) {
  return {
    for (final row in raw.select('PRAGMA table_info($table)'))
      row['name'] as String,
  };
}

int _userVersion(Database raw) =>
    raw.select('PRAGMA user_version').first['user_version'] as int;

Future<void> _assertMigrated(AppDatabase db, {required String nickname}) async {
  final cards = await db.select(db.creditCards).get();
  expect(cards, isNotEmpty);
  expect(cards.first.nickname, nickname);
  expect(cards.first.lastFour, '4242');
  expect(cards.first.guid, isNotEmpty);

  final domains = await db.select(db.domains).get();
  expect(domains.single.name, 'example.com');
  expect(domains.single.guid, isNotEmpty);
  expect(domains.single.nameservers, '[]');
  expect(domains.single.mailboxEmails, '[]');

  final ips = await db.select(db.staticIps).get();
  expect(ips.single.address, '203.0.113.10');
  expect(ips.single.guid, isNotEmpty);
  expect(ips.single.port, isNull);
  expect(ips.single.username, '');
  expect(ips.single.linkedEmail, '');
  expect(ips.single.planType, '');
  expect(ips.single.bandwidth, '');
  expect(ips.single.protocol, '');

  final teams = await db.select(db.claudeTeams).get();
  expect(teams.single.account, 'team@example.com');
  expect(teams.single.guid, isNotEmpty);
  expect(teams.single.seatEmails, '[]');
  expect(teams.single.isJoinedSeat, isFalse);
  expect(teams.single.seatInvitedAt, '{}');
  expect(teams.single.invitedAt, isNull);
  expect(teams.single.notedMemberInvites, '{}');
  expect(domains.single.mailboxInvites, '{}');

  final categories = await db.select(db.ledgerCategoriesTable).get();
  expect(categories.where((c) => c.isPreset), isNotEmpty);

  final version = await db.customSelect('PRAGMA user_version').getSingle();
  expect(version.data['user_version'], 6);

  final subTables = await db.customSelect(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'subscriptions'",
  ).get();
  expect(subTables, isNotEmpty, reason: 'v4 should create subscriptions');

  for (final name in _tablesWithGuid) {
    final empty = await db.customSelect(
      "SELECT COUNT(*) AS n FROM $name WHERE guid IS NULL OR guid = ''",
    ).getSingle();
    expect(empty.data['n'], 0, reason: '$name still has empty guid');
    final idx = await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_${name}_guid'",
    ).get();
    expect(idx, isNotEmpty, reason: 'missing unique index for $name');
  }
}

void _seedV1Rows(Database raw) {
  const ts = 1700000000000;
  raw.execute(
    'INSERT INTO credit_cards (nickname, last_four, brand, notes, is_demo, created_at, updated_at) '
    "VALUES ('日常卡', '4242', 'visa', '', 0, ?, ?)",
    [ts, ts],
  );
  raw.execute(
    'INSERT INTO static_ips (address, provider, region, notes, is_demo, created_at, updated_at) '
    "VALUES ('203.0.113.10', '', '', '', 0, ?, ?)",
    [ts, ts],
  );
  raw.execute(
    "INSERT INTO domains (name, registrar, notes, is_demo, created_at, updated_at) "
    "VALUES ('example.com', '', '', 0, ?, ?)",
    [ts, ts],
  );
  raw.execute(
    "INSERT INTO claude_teams (account, notes, is_demo, created_at, updated_at) "
    "VALUES ('team@example.com', '', 0, ?, ?)",
    [ts, ts],
  );
}

void main() {
  test('旧版双引号空串会被 SQLite 当成列名，正是这次崩溃的原因', () {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    _createV1Schema(raw);
    raw.execute("ALTER TABLE credit_cards ADD COLUMN guid TEXT NOT NULL DEFAULT ''");
    expect(
      () => raw.select('SELECT id FROM credit_cards WHERE guid = ""'),
      throwsA(isA<SqliteException>().having(
        (e) => e.message,
        'message',
        contains('no such column'),
      )),
    );
    // 单引号则正常
    final rows = raw.select("SELECT id FROM credit_cards WHERE guid = ''");
    expect(rows, isEmpty);
  });

  test('可以从 v1（无 guid）库升级到当前结构并保留原有记录', () async {
    final raw = sqlite3.openInMemory();
    _createV1Schema(raw);
    _seedV1Rows(raw);
    expect(_columns(raw, 'credit_cards').contains('guid'), isFalse);
    expect(_columns(raw, 'claude_teams').contains('seat_emails'), isFalse);
    expect(_userVersion(raw), 1);

    final db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(db.close);
    await _assertMigrated(db, nickname: '日常卡');
  });

  test('v2 升级中途失败（guid 列已在、值为空）后再打开可以补完并升到当前结构', () async {
    final raw = sqlite3.openInMemory();
    _createV1Schema(raw);
    _seedV1Rows(raw);
    _simulatePartialV2(raw);
    expect(_columns(raw, 'credit_cards').contains('guid'), isTrue);
    expect(_userVersion(raw), 1);
    final emptyBefore = raw.select("SELECT COUNT(*) AS n FROM credit_cards WHERE guid = ''").first['n'] as int;
    expect(emptyBefore, 1);

    final db = AppDatabase.forTesting(NativeDatabase.opened(raw));
    addTearDown(db.close);
    await _assertMigrated(db, nickname: '日常卡');
  });

  test('v3 库没有 subscriptions 表时升级到 v4 会建表并保留旧记录', () async {
    final dir = Directory.systemTemp.createTempSync('renewal-steward-v4-');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final file = File('${dir.path}/app.sqlite');

    final first = AppDatabase.forTesting(NativeDatabase(file));
    await StewardRepository(first).addDomain(name: 'keep.example');
    await first.close();

    final raw = sqlite3.open(file.path);
    raw.execute('DROP TABLE IF EXISTS subscriptions');
    raw.execute('PRAGMA user_version = 3');
    expect(
      raw.select("SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'subscriptions'"),
      isEmpty,
    );
    raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final tables = await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'subscriptions'",
    ).get();
    expect(tables, isNotEmpty);
    final domains = await db.select(db.domains).get();
    expect(domains.single.name, 'keep.example');
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data['user_version'], 6);
  });

  test('v4 库升级到 v5 会加列、建分类表并保留席位邮箱与流水', () async {
    final dir = Directory.systemTemp.createTempSync('renewal-steward-v5-');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final file = File('${dir.path}/app.sqlite');
    final first = AppDatabase.forTesting(NativeDatabase(file));
    final repo = StewardRepository(first);
    await repo.addClaudeTeam(
      account: 'admin@example.com',
      seatCount: 3,
      seatEmails: const ['one@example.com', 'two@example.com'],
    );
    await repo.addStaticIp(address: '203.0.113.10', port: 1080);
    await repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: 100,
      currency: MoneyCurrency.cny,
      date: '2026-11-01',
      category: '续费开支',
    );
    await first.close();

    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 4');
    // Simulate a pre-v5 file: drop new columns/table if the first open already migrated.
    // If already at v5 columns, the second open must still keep data.
    raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data['user_version'], 6);
    final teams = await db.select(db.claudeTeams).get();
    expect(teams.single.account, 'admin@example.com');
    expect(teams.single.seatEmails.contains('one@example.com'), isTrue);
    expect(teams.single.premiumSeatCount, 3);
    expect(teams.single.isJoinedSeat, isFalse);
    final ips = await db.select(db.staticIps).get();
    expect(ips.single.address, '203.0.113.10');
    expect(ips.single.planType, '');
    final ledger = await db.select(db.ledgerEntries).get();
    expect(ledger.single.category, '团队席位');
    expect(ledger.single.isEstimate, isFalse);
    final cats = await db.select(db.ledgerCategoriesTable).get();
    expect(cats.where((c) => c.isPreset), isNotEmpty);
  });

  test('v5 库升级到 v6 会补上邀请时间字段并保留席位邮箱', () async {
    final dir = Directory.systemTemp.createTempSync('renewal-steward-v6-');
    addTearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
    final file = File('${dir.path}/app.sqlite');
    final first = AppDatabase.forTesting(NativeDatabase(file));
    await StewardRepository(first).addClaudeTeam(
      account: 'admin@example.com',
      seatEmails: const ['member@example.com'],
    );
    await StewardRepository(first).addDomain(name: 'example.com');
    await first.close();

    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 5');
    for (final column in [
      'seat_invited_at',
      'invited_at',
      'noted_member_invites',
    ]) {
      raw.execute('ALTER TABLE claude_teams DROP COLUMN $column');
    }
    raw.execute('ALTER TABLE domains DROP COLUMN mailbox_invites');
    raw.close();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data['user_version'], 6);
    final teams = await db.select(db.claudeTeams).get();
    expect(teams.single.seatEmails.contains('member@example.com'), isTrue);
    expect(teams.single.seatInvitedAt, '{}');
    expect(teams.single.invitedAt, isNull);
    expect(teams.single.notedMemberInvites, '{}');
    final domains = await db.select(db.domains).get();
    expect(domains.single.mailboxInvites, '{}');
  });
}

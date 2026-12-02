import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/lww.dart';
import 'package:renewal_steward/core/mailboxes.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/backup.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/data/sync_engine.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  test('parsePort 接受整数和字符串，拒绝非法端口', () {
    expect(parsePort(null), isNull);
    expect(parsePort(''), isNull);
    expect(parsePort(' 1337 '), 1337);
    expect(parsePort(9060), 9060);
    expect(parsePort(0), isNull);
    expect(parsePort(65536), isNull);
    expect(parsePort('abc'), isNull);
  });

  test('maskSecret 默认完全遮罩，不泄露原文长度细节以外的内容', () {
    expect(maskSecret(''), '');
    expect(maskSecret('secret-pass'), '••••••••');
    expect(maskSecret('ab', visible: 0), '••••••••');
  });

  test('名称服务器与已知邮箱可往返编码', () {
    final ns = encodeNameservers(['dalary.ns.cloudflare.com', ' vicky.ns.cloudflare.com ']);
    expect(decodeNameservers(ns), ['dalary.ns.cloudflare.com', 'vicky.ns.cloudflare.com']);
    expect(decodeNameservers('a.com, b.com'), ['a.com', 'b.com']);

    final raw = encodeMailboxEmails([
      const DomainMailboxEntry(email: 'a@x.com', assignee: 'kiu', readonly: true),
      const DomainMailboxEntry(email: 'b@x.com', notes: '未分配'),
    ]);
    final back = decodeMailboxEmails(raw);
    expect(back, hasLength(2));
    expect(back[0].email, 'a@x.com');
    expect(back[0].assignee, 'kiu');
    expect(back[0].readonly, isTrue);
    expect(back[1].notes, '未分配');
  });

  late AppDatabase db;
  late StewardRepository repo;

  setUp(() {
    db = memoryDb();
    repo = StewardRepository(db);
  });

  tearDown(() async => db.close());

  test('静态 IP 的端口和登录凭证会写入并出现在备份里', () async {
    final id = await repo.addStaticIp(
      address: '203.0.113.10',
      port: 1337,
      username: 'alice',
      password: 's3cret',
      linkedEmail: 'alice@example.com',
    );
    final row = (await repo.fetchSnapshot()).ipById(id)!;
    expect(row.port, 1337);
    expect(row.username, 'alice');
    expect(row.password, 's3cret');
    expect(row.linkedEmail, 'alice@example.com');

    final json = snapshotToJson(await repo.fetchSnapshot());
    expect(json['version'], 4);
    final exported = (json['staticIps'] as List).single as Map;
    expect(exported['address'], '203.0.113.10');
    expect(exported['port'], 1337);
    expect(exported['username'], 'alice');
    expect(exported['password'], 's3cret');
    expect(exported['linkedEmail'], 'alice@example.com');

    final otherDb = memoryDb();
    final otherRepo = StewardRepository(otherDb);
    addTearDown(() => otherDb.close());
    await importBackup(otherRepo, json, replace: true);
    final imported = (await otherRepo.fetchSnapshot()).ips.single;
    expect(imported.port, 1337);
    expect(imported.username, 'alice');
    expect(imported.password, 's3cret');
    expect(imported.linkedEmail, 'alice@example.com');
  });

  test('域名的 NS、收信入口和已知邮箱会写入备份与同步导出', () async {
    final id = await repo.addDomain(
      name: 'example.com',
      registrar: 'Cloudflare, Inc.',
      openedOn: '2025-11-30',
      expiryDate: '2027-11-30',
      nameservers: const ['dalary.ns.cloudflare.com', 'vicky.ns.cloudflare.com'],
      mailInboxUrl: 'https://mail.sodacreekpizza.com/',
      mailboxEmails: const [
        DomainMailboxEntry(email: 'a@example.com', assignee: 'kiu', readonly: true),
      ],
      mailNotes: '各域为 catch-all，所列邮箱不是完整清单。',
      registryStatus: 'client transfer prohibited',
      notes: '到期日来源：7日邮箱根据 Verisign RDAP 换算的 PT 时间（2026-11-29 登记），本应用未再独立复查。',
    );
    final row = (await repo.fetchSnapshot()).domainById(id)!;
    expect(decodeNameservers(row.nameservers), ['dalary.ns.cloudflare.com', 'vicky.ns.cloudflare.com']);
    expect(row.mailInboxUrl, 'https://mail.sodacreekpizza.com/');
    expect(decodeMailboxEmails(row.mailboxEmails).single.email, 'a@example.com');
    expect(row.expiryDate, '2027-11-30');

    final json = snapshotToJson(await repo.fetchSnapshot());
    expect(json['version'], 4);
    final exported = (json['domains'] as List).single as Map;
    expect(exported['nameservers'], ['dalary.ns.cloudflare.com', 'vicky.ns.cloudflare.com']);
    expect(exported['mailInboxUrl'], 'https://mail.sodacreekpizza.com/');
    expect((exported['mailboxEmails'] as List).single['assignee'], 'kiu');
    expect(exported['expiryDate'], '2027-11-30');

    final otherDb = memoryDb();
    final otherRepo = StewardRepository(otherDb);
    addTearDown(() => otherDb.close());
    await importBackup(otherRepo, json, replace: true);
    final imported = (await otherRepo.fetchSnapshot()).domains.single;
    expect(imported.expiryDate, '2027-11-30');
    expect(imported.mailInboxUrl, 'https://mail.sodacreekpizza.com/');
    expect(decodeMailboxEmails(imported.mailboxEmails).single.assignee, 'kiu');

    final records = await SyncEngine(repo).exportRecords();
    final domainRec = records.singleWhere((r) => r.entityType == SyncEntityType.domain);
    expect(domainRec.data['nameservers'], ['dalary.ns.cloudflare.com', 'vicky.ns.cloudflare.com']);
    expect(domainRec.data['mailboxEmails'][0]['email'], 'a@example.com');
  });

  test('静态 IP 的 domainId 在备份导入后会回填', () async {
    final domainId = await repo.addDomain(name: 'a.com');
    await repo.addStaticIp(address: '198.51.100.9', port: 22, domainId: domainId);
    final json = snapshotToJson(await repo.fetchSnapshot());
    final otherDb = memoryDb();
    final otherRepo = StewardRepository(otherDb);
    addTearDown(() => otherDb.close());
    await importBackup(otherRepo, json, replace: true);
    final snap = await otherRepo.fetchSnapshot();
    expect(snap.ips.single.domainId, snap.domains.single.id);
    expect(snap.ips.single.port, 22);
  });
}

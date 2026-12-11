import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/core/lww.dart';
import 'package:renewal_steward/core/mailboxes.dart';
import 'package:renewal_steward/core/members.dart';
import 'package:renewal_steward/core/seats.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/backup.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/data/sync_engine.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late StewardRepository repo;

  setUp(() {
    db = memoryDb();
    repo = StewardRepository(db);
  });

  tearDown(() => db.close());

  test('已确认席位归到所属管理员，管理员自己不进子号', () async {
    final teamId = await repo.addClaudeTeam(
      account: 'admin@nami.test',
      workspaceName: 'Nami',
      seatCount: 3,
      seatEmails: const ['admin@nami.test', 'aya@nami.test', 'ken@nami.test'],
      openedOn: '2026-01-01',
      expiryDate: '2026-12-15',
      billingCycle: BillingCycle.monthly,
    );
    final snap = await repo.fetchSnapshot();
    final members = snap.members;
    expect(members.map((m) => m.email).toList(), [
      'aya@nami.test',
      'ken@nami.test',
    ]);
    for (final member in members) {
      expect(member.source, MemberSource.managedTeam);
      expect(member.teamId, teamId);
      expect(member.sourceLabel, 'Nami');
      expect(member.expiry, DateTime(2026, 12, 15));
      expect(member.expiryBasis, MemberExpiryBasis.adminStoredExpiry);
    }
    expect(snap.teams, hasLength(1));
  });

  test('没有填写到期日时，每月和每 30 天都按开通日起 30 天，更长周期按管理员所选', () {
    final monthly = adminAlignedExpiry(
      _team(openedOn: '2026-01-01', billingCycle: 'monthly'),
      from: DateTime(2026, 2, 15),
    );
    expect(monthly.basis, MemberExpiryBasis.default30Days);
    expect(monthly.date, DateTime(2026, 3, 2));

    final yearly = adminAlignedExpiry(
      _team(openedOn: '2026-01-01', billingCycle: 'yearly'),
      from: DateTime(2026, 6, 1),
    );
    expect(yearly.basis, MemberExpiryBasis.adminCycle);
    expect(yearly.date, DateTime(2027, 1, 1));
  });

  test('外部成员保留邀请时间，没有管理员周期时不编造到期日', () async {
    await repo.addClaudeTeam(
      account: 'outside@partner.test',
      workspaceName: '外部工作区',
      isJoinedSeat: true,
      openedOn: '2026-01-01',
      billingCycle: BillingCycle.every30Days,
      invitedAt: '2026-03-04',
    );
    final snap = await repo.fetchSnapshot();
    final member = snap.members.single;
    expect(member.source, MemberSource.externalWorkspace);
    expect(member.sourceLabel, '外部工作区');
    expect(member.expiry, isNull);
    expect(member.expiryBasis, MemberExpiryBasis.none);
    expect(member.invitedAt, '2026-03-04');
    expect(memberExpiryText(member), contains('不会编造到期日'));

    await repo.updateClaudeTeam(
      id: member.joinedSeatId!,
      account: 'outside@partner.test',
      isJoinedSeat: true,
      workspaceName: '外部工作区',
      expiryDate: '2026-12-10',
      updateInvitedAt: true,
      invitedAt: '2026-03-04',
    );
    final dated = (await repo.fetchSnapshot()).members.single;
    expect(dated.expiry, DateTime(2026, 12, 10));
    expect(dated.invitedAt, '2026-03-04');
  });

  test('同一邮箱只出现一次，席位归属优先于外部记录', () async {
    final teamId = await repo.addClaudeTeam(
      account: 'admin@nami.test',
      seatEmails: const ['aya@nami.test'],
      expiryDate: '2026-08-01',
    );
    await repo.addClaudeTeam(
      account: 'aya@nami.test',
      workspaceName: '旧的外部团队',
      isJoinedSeat: true,
      invitedAt: '2026-02-02',
    );
    final snap = await repo.fetchSnapshot();
    expect(snap.teams, hasLength(2));
    expect(snap.members, hasLength(1));
    final member = snap.members.single;
    expect(member.teamId, teamId);
    expect(member.source, MemberSource.managedTeam);
    expect(member.joinedSeatId, isNotNull);
    expect(member.invitedAt, '2026-02-02');
    expect(member.expiry, DateTime(2026, 8, 1));
  });

  test('代理地址里的用户名和口令不会变成成员邮箱', () async {
    await repo.addClaudeTeam(
      account: 'admin@nami.test',
      notes:
          '线路 socks5://user:s3cret@proxy.example:1080\n'
          '备用 https://alice:s3cret@files.example/path',
    );
    expect((await repo.fetchSnapshot()).members, isEmpty);

    await repo.addClaudeTeam(
      account: 'other-admin@nami.test',
      notes: '待确认 real@nami.test。线路 socks5://user:s3cret@proxy.example:1080',
    );
    final members = (await repo.fetchSnapshot()).members;
    expect(members.map((m) => m.email).toList(), ['real@nami.test']);
    expect(members.single.source, MemberSource.unbound);
  });

  test('外部成员没有邀请日字段时，显示备注里写明的邀请时间，手改后以手改为准', () async {
    await repo.addClaudeTeam(
      account: 'lwx@example.com',
      isJoinedSeat: true,
      workspaceName: '外部工作区',
      notes: '邀请时间：2026-11-14 7:22 AM PT。邀请正文写明受邀加入。',
    );
    await repo.addClaudeTeam(
      account: 'bjx@example.com',
      isJoinedSeat: true,
      notes: '邀请时间: 2026-11-15 4:08 AM PT',
    );
    await repo.addClaudeTeam(
      account: 'quiet@example.com',
      isJoinedSeat: true,
      notes: '备注里没有邀请时间。',
    );
    await repo.addClaudeTeam(
      account: 'bad@example.com',
      isJoinedSeat: true,
      notes: '邀请时间：2026-13-40',
    );

    final byEmail = {
      for (final member in (await repo.fetchSnapshot()).members)
        member.email: member,
    };
    expect(byEmail['lwx@example.com']!.invitedAt, '2026-11-14');
    expect(byEmail['lwx@example.com']!.inviteText, '2026-11-14 7:22 AM PT');
    expect(byEmail['bjx@example.com']!.inviteText, '2026-11-15 4:08 AM PT');
    expect(byEmail['quiet@example.com']!.invitedAt, isNull);
    expect(byEmail['bad@example.com']!.invitedAt, isNull);

    await repo.setMemberInvitedAt(
      email: 'lwx@example.com',
      invitedAt: '2026-12-01',
    );
    final edited = memberByEmail(
      (await repo.fetchSnapshot()).members,
      'lwx@example.com',
    )!;
    expect(edited.invitedAt, '2026-12-01');
    expect(edited.inviteText, '2026-12-01');
  });

  test('域名和备注里未确认的邮箱保持未绑定，并排除订阅 Gmail、info@ 和代理账号', () async {
    final domainId = await repo.addDomain(
      name: 'nami.test',
      mailboxEmails: const [
        DomainMailboxEntry(email: 'new@nami.test'),
        DomainMailboxEntry(email: 'info@nami.test'),
        DomainMailboxEntry(email: 'person@gmail.com'),
        DomainMailboxEntry(email: 'proxy@nami.test'),
      ],
    );
    await repo.addDomain(
      name: 'other.test',
      mailboxEmails: const [
        DomainMailboxEntry(email: 'plain@other.test'),
        DomainMailboxEntry(email: 'hinted@other.test', notes: 'Claude 团队成员'),
      ],
    );
    await repo.addClaudeTeam(
      account: 'admin@nami.test',
      domainId: domainId,
      notes: '也许是 stray@nami.test，还有 info@vendor.test',
    );
    await repo.addSubscription(name: 'Grok', account: 'person@gmail.com');
    await repo.addStaticIp(address: '203.0.113.8', username: 'proxy@nami.test');

    final members = (await repo.fetchSnapshot()).members;
    final byEmail = {for (final member in members) member.email: member};
    expect(
      byEmail.keys,
      containsAll(['new@nami.test', 'hinted@other.test', 'stray@nami.test']),
    );
    expect(byEmail.keys, isNot(contains('info@nami.test')));
    expect(byEmail.keys, isNot(contains('info@vendor.test')));
    expect(byEmail.keys, isNot(contains('person@gmail.com')));
    expect(byEmail.keys, isNot(contains('proxy@nami.test')));
    expect(byEmail.keys, isNot(contains('plain@other.test')));
    expect(byEmail.keys, isNot(contains('admin@nami.test')));
    for (final email in [
      'new@nami.test',
      'hinted@other.test',
      'stray@nami.test',
    ]) {
      expect(byEmail[email]!.source, MemberSource.unbound);
      expect(byEmail[email]!.teamId, isNull);
      expect(byEmail[email]!.sourceLabel, '未绑定');
      expect(byEmail[email]!.expiry, isNull);
    }
  });

  test('手动绑定写入席位邮箱，换团队会从原来的席位移走，子号仍只有一张卡片', () async {
    final first = await repo.addClaudeTeam(
      account: 'admin-a@nami.test',
      workspaceName: '团队 A',
      seatCount: 2,
    );
    final second = await repo.addClaudeTeam(
      account: 'admin-b@nami.test',
      workspaceName: '团队 B',
      notes: '待确认 guest@nami.test',
    );
    await repo.setMemberInvitedAt(
      email: 'guest@nami.test',
      invitedAt: '2026-04-01',
    );

    var snap = await repo.fetchSnapshot();
    expect(snap.members.single.source, MemberSource.unbound);
    expect(snap.members.single.invitedAt, '2026-04-01');
    expect(snap.teams, hasLength(2));

    await repo.bindMember(email: 'guest@nami.test', teamId: first);
    snap = await repo.fetchSnapshot();
    expect(snap.teams, hasLength(2));
    expect(snap.members, hasLength(1));
    expect(snap.members.single.teamId, first);
    expect(snap.members.single.sourceLabel, '团队 A');
    expect(snap.members.single.invitedAt, '2026-04-01');
    expect(
      decodeSeatEmails(snap.teamById(first)!.seatEmails),
      contains('guest@nami.test'),
    );
    expect(decodeSeatEmails(snap.teamById(second)!.seatEmails), isEmpty);

    await repo.bindMember(email: 'Guest@nami.test', teamId: second);
    snap = await repo.fetchSnapshot();
    expect(snap.members, hasLength(1));
    expect(snap.members.single.teamId, second);
    expect(snap.members.single.invitedAt, '2026-04-01');
    expect(decodeSeatEmails(snap.teamById(first)!.seatEmails), isEmpty);
    expect(decodeSeatEmails(snap.teamById(second)!.seatEmails), [
      'guest@nami.test',
    ]);

    await repo.bindMember(email: 'guest@nami.test', teamId: null);
    snap = await repo.fetchSnapshot();
    expect(snap.members.single.source, MemberSource.unbound);
    expect(snap.members.single.invitedAt, '2026-04-01');
    expect(decodeSeatEmails(snap.teamById(second)!.seatEmails), isEmpty);
  });

  test('邀请时间记在原团队记录上，同步缺字段时不覆盖，也不复制成员', () async {
    await repo.addClaudeTeam(
      account: 'admin@nami.test',
      seatEmails: const ['aya@nami.test'],
      expiryDate: '2026-09-01',
    );
    await repo.setMemberInvitedAt(
      email: 'aya@nami.test',
      invitedAt: '2026-01-09',
    );
    final before = await repo.fetchSnapshot();
    final team = before.teams.single;
    expect(decodeInviteMap(team.seatInvitedAt)['aya@nami.test'], '2026-01-09');
    expect(before.members.single.invitedAt, '2026-01-09');

    final records = await SyncEngine(repo).exportRecords();
    final payload = records.singleWhere(
      (r) => r.entityType == SyncEntityType.claudeTeam,
    );
    expect(payload.data['seatInvitedAt'], {'aya@nami.test': '2026-01-09'});
    expect(
      records.where((r) => r.entityType == SyncEntityType.claudeTeam),
      hasLength(1),
    );

    final kept = await SyncEngine(repo).applyIncoming([
      SyncRecord(
        guid: team.guid,
        entityType: SyncEntityType.claudeTeam,
        updatedAt: team.updatedAt.add(const Duration(minutes: 5)),
        data: {
          'account': 'admin@nami.test',
          'seatCount': 1,
          'seatEmails': ['aya@nami.test'],
          'notes': '同步没带邀请日',
        },
      ),
    ]);
    expect(kept.applied, 1);
    final afterKeep = await repo.fetchSnapshot();
    expect(afterKeep.teams, hasLength(1));
    expect(afterKeep.members.single.invitedAt, '2026-01-09');
    expect(afterKeep.teams.single.notes, '同步没带邀请日');

    await SyncEngine(repo).applyIncoming([
      SyncRecord(
        guid: team.guid,
        entityType: SyncEntityType.claudeTeam,
        updatedAt: team.updatedAt.add(const Duration(minutes: 10)),
        data: {
          'account': 'admin@nami.test',
          'seatEmails': ['aya@nami.test'],
          'seatInvitedAt': {'aya@nami.test': '2026-05-05'},
          'createdAt': team.createdAt.toUtc().toIso8601String(),
        },
      ),
    ]);
    final after = await repo.fetchSnapshot();
    expect(after.teams, hasLength(1));
    expect(after.members.single.invitedAt, '2026-05-05');

    final encoded = encodeBackup(after);
    final restoredDb = memoryDb();
    addTearDown(restoredDb.close);
    await importBackup(
      StewardRepository(restoredDb),
      decodeBackup(encoded),
      replace: true,
    );
    final restored = await StewardRepository(restoredDb).fetchSnapshot();
    expect(restored.members.single.email, 'aya@nami.test');
    expect(restored.members.single.invitedAt, '2026-05-05');
    expect(restored.teams, hasLength(1));
  });

  test('没有工作区名时，分组标题用管理员账户', () async {
    await repo.addClaudeTeam(
      account: 'solo@nami.test',
      seatEmails: const ['member@nami.test'],
    );
    final snap = await repo.fetchSnapshot();
    final group = groupTeamMembers(snap.members, teams: snap.teams).single;
    expect(group.kind, MemberGroupKind.managedTeam);
    expect(group.title, 'solo@nami.test');
    expect(group.roleLine, '管理员');
    expect(group.countLabel, '1 名成员');
    expect(group.members.single.teamId, group.teamId);
  });

  test('子号按团队和工作区分组，未绑定放在最后，不改成员本身', () async {
    final early = await repo.addClaudeTeam(
      account: 'admin-early@nami.test',
      workspaceName: '早到期',
      seatCount: 2,
      seatEmails: const ['ken@nami.test', 'aya@nami.test'],
      expiryDate: '2026-05-01',
      notes: '待确认 stray@nami.test',
    );
    final later = await repo.addClaudeTeam(
      account: 'admin-later@nami.test',
      workspaceName: '晚到期',
      seatCount: 2,
      seatEmails: const ['mio@nami.test', 'ken@nami.test'],
      expiryDate: '2026-11-01',
    );
    final sameNameA = await repo.addClaudeTeam(
      account: 'a@same.test',
      workspaceName: '同名',
      seatEmails: const ['one@same.test'],
    );
    final sameNameB = await repo.addClaudeTeam(
      account: 'b@same.test',
      workspaceName: '同名',
      seatEmails: const ['two@same.test'],
    );
    await repo.addClaudeTeam(
      account: 'soon@partner.test',
      workspaceName: '伙伴工作室',
      isJoinedSeat: true,
      expiryDate: '2026-04-01',
    );
    await repo.addClaudeTeam(
      account: 'also@partner.test',
      workspaceName: '伙伴工作室',
      isJoinedSeat: true,
      expiryDate: '2026-07-01',
    );
    await repo.addClaudeTeam(
      account: 'other@north.test',
      workspaceName: 'Northwind',
      isJoinedSeat: true,
    );
    await repo.addClaudeTeam(
      account: 'blank@external.test',
      isJoinedSeat: true,
    );
    await repo.addDomain(
      name: 'nami.test',
      mailboxEmails: const [
        DomainMailboxEntry(email: 'loose@nami.test', notes: '团队成员'),
      ],
    );

    final snap = await repo.fetchSnapshot();
    final members = snap.members;
    final before = members.map((member) => member.email).toList();
    final groups = groupTeamMembers(members, teams: snap.teams);
    expect(members.map((member) => member.email).toList(), before);

    expect(groups.map((group) => group.title).toList(), [
      '伙伴工作室',
      '早到期',
      '晚到期',
      'Northwind',
      '同名',
      '同名',
      '外部团队',
      '多个团队',
      '未绑定',
    ]);
    expect(groups.map((group) => group.kind).toList(), [
      MemberGroupKind.externalWorkspace,
      MemberGroupKind.managedTeam,
      MemberGroupKind.managedTeam,
      MemberGroupKind.externalWorkspace,
      MemberGroupKind.managedTeam,
      MemberGroupKind.managedTeam,
      MemberGroupKind.externalWorkspace,
      MemberGroupKind.ambiguous,
      MemberGroupKind.unbound,
    ]);

    final emails = [
      for (final group in groups)
        for (final member in group.members) member.email,
    ];
    expect(emails.toSet(), hasLength(emails.length));
    expect(emails.toSet(), before.toSet());

    expect(groups.first.roleLine, '管理员不在本应用');
    expect(groups.first.countLabel, '2 名成员');
    expect(groups.first.members.map((member) => member.email).toList(), [
      'soon@partner.test',
      'also@partner.test',
    ]);
    expect(groups.first.teamId, isNull);

    final earlyGroup = groups[1];
    expect(earlyGroup.teamId, early);
    expect(earlyGroup.roleLine, '管理员 admin-early@nami.test');
    expect(earlyGroup.members.single.email, 'aya@nami.test');
    expect(
      identical(
        earlyGroup.members.single,
        members.singleWhere((m) => m.email == 'aya@nami.test'),
      ),
      isTrue,
    );

    expect(groups[2].teamId, later);
    expect(groups[2].members.single.email, 'mio@nami.test');
    expect(groups[4].teamId, sameNameA);
    expect(groups[4].roleLine, '管理员 a@same.test');
    expect(groups[5].teamId, sameNameB);
    expect(groups[5].roleLine, '管理员 b@same.test');
    expect(groups[6].title, '外部团队');
    expect(groups[6].roleLine, '管理员不在本应用');

    final ken = members.singleWhere(
      (member) => member.email == 'ken@nami.test',
    );
    final ambiguous = groups.singleWhere(
      (group) => group.kind == MemberGroupKind.ambiguous,
    );
    expect(ambiguous.roleLine, '同时出现在多个团队');
    expect(ambiguous.members, [ken]);
    expect(ken.teamId, isNull);
    expect(ken.ambiguousTeamIds, containsAll([early, later]));

    final unbound = groups.last;
    expect(unbound.kind, MemberGroupKind.unbound);
    expect(unbound.roleLine, '尚未绑定团队');
    expect(unbound.members.map((member) => member.email).toList(), [
      'loose@nami.test',
      'stray@nami.test',
    ]);
    for (final member in unbound.members) {
      expect(member.teamId, isNull);
      expect(member.source, MemberSource.unbound);
    }
  });

  test('绑定后成员从「未绑定」进入对应团队分组', () async {
    final teamId = await repo.addClaudeTeam(
      account: 'admin@nami.test',
      workspaceName: 'Nami',
      notes: '待确认 guest@nami.test',
    );
    var snap = await repo.fetchSnapshot();
    var groups = groupTeamMembers(snap.members, teams: snap.teams);
    expect(groups.single.kind, MemberGroupKind.unbound);
    expect(groups.single.members.single.email, 'guest@nami.test');
    expect(groups.single.members.single.teamId, isNull);

    await repo.bindMember(email: 'guest@nami.test', teamId: teamId);
    snap = await repo.fetchSnapshot();
    expect(snap.members, hasLength(1));
    groups = groupTeamMembers(snap.members, teams: snap.teams);
    expect(groups.single.kind, MemberGroupKind.managedTeam);
    expect(groups.single.teamId, teamId);
    expect(groups.single.title, 'Nami');
    expect(groups.single.roleLine, '管理员 admin@nami.test');
    expect(groups.single.members.single.email, 'guest@nami.test');
    expect(groups.single.members.single.teamId, teamId);
    expect(groups.single.members.single.source, MemberSource.managedTeam);
  });
}

ClaudeTeam _team({required String openedOn, required String billingCycle}) {
  final now = DateTime.utc(2026, 1, 1);
  return ClaudeTeam(
    id: 1,
    guid: 'team-guid',
    account: 'admin@nami.test',
    seatCount: 1,
    seatEmails: '[]',
    openedOn: openedOn,
    billingCycle: billingCycle,
    notes: '',
    status: 'active',
    isJoinedSeat: false,
    workspaceName: '',
    premiumSeatCount: 0,
    standardSeatCount: 0,
    seatInvitedAt: '{}',
    notedMemberInvites: '{}',
    isDemo: false,
    createdAt: now,
    updatedAt: now,
    currency: 'USD',
  );
}

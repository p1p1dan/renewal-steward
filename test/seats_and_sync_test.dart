import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:renewal_steward/core/clock.dart';
import 'package:renewal_steward/core/lww.dart';
import 'package:renewal_steward/core/seats.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/backup.dart';
import 'package:renewal_steward/data/demo_data.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/data/sync_engine.dart';
import 'package:renewal_steward/services/sync_client.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  group('席位邮箱', () {
    test('normalize 补齐规则：截到席位数并去掉末尾空位', () {
      expect(normalizeSeatEmails(5, ['a@x.com', 'b@x.com']), ['a@x.com', 'b@x.com']);
      expect(normalizeSeatEmails(2, ['a@x.com', '', 'c@x.com', 'd@x.com']), ['a@x.com']);
      expect(normalizeSeatEmails(3, ['a@x.com', '', 'c@x.com']), ['a@x.com', '', 'c@x.com']);
      expect(normalizeSeatEmails(3, ['a@x.com', '', '']), ['a@x.com']);
      expect(filledSeatCount(['a', '', 'b']), 2);
      expect(
        seatUsageLine(
          seatCount: 4,
          premiumSeatCount: 0,
          standardSeatCount: 0,
          seatEmails: ['a', '', 'b'],
        ),
        '席位 2/4',
      );
      expect(
        seatUsageLine(
          seatCount: 9,
          premiumSeatCount: 3,
          standardSeatCount: 6,
          seatEmails: ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'],
        ),
        '席位 8/9 · 3 个高级席，6 个标准席',
      );
    });

    test('增加席位补空，减少时能判断是否丢掉已填邮箱', () {
      expect(alignSeatEmailSlots(4, ['a@x.com']), ['a@x.com', '', '', '']);
      expect(reducingWouldDropEmails(1, ['a@x.com', '', 'b@x.com']), isTrue);
      expect(reducingWouldDropEmails(2, ['a@x.com', '', '']), isFalse);
      expect(droppedFilledCount(1, ['a@x.com', 'b@x.com', 'c@x.com']), 2);
    });

    test('编解码 JSON 往返', () {
      final raw = encodeSeatEmails(5, ['one@x.com', '', 'three@x.com']);
      expect(decodeSeatEmails(raw), ['one@x.com', '', 'three@x.com']);
    });
  });

  group('LWW', () {
    final older = DateTime.utc(2026, 1, 1, 8);
    final newer = DateTime.utc(2026, 1, 1, 9);
    test('较新的传入记录获胜', () {
      expect(incomingWins(incomingUpdatedAt: newer, existingUpdatedAt: older), isTrue);
      expect(incomingWins(incomingUpdatedAt: older, existingUpdatedAt: newer), isFalse);
    });
    test('时间相同或缺失时已有记录获胜', () {
      expect(incomingWins(incomingUpdatedAt: newer, existingUpdatedAt: newer), isFalse);
      expect(
        lwwCompare(incomingUpdatedAt: newer, existingUpdatedAt: newer),
        LwwWinner.equalExisting,
      );
      expect(incomingWins(incomingUpdatedAt: null, existingUpdatedAt: older), isFalse);
      expect(incomingWins(incomingUpdatedAt: newer, existingUpdatedAt: null), isTrue);
    });
  });

  group('同步客户端辅助', () {
    test('normalize 地址并拼出鉴权头', () {
      expect(normalizeSyncBase('https://ex.com/sync/'), 'https://ex.com/sync');
      final uri = syncUri('https://ex.com/sync/', '/v1/status');
      expect(uri.toString(), 'https://ex.com/sync/v1/status');
      expect(syncUri('not-a-url', '/v1/status'), isNull);
      expect(syncHeaders('secret')['Authorization'], 'Bearer secret');
      expect(syncHeaders('secret')['X-API-Token'], 'secret');
    });
  });

  group('仓库与同步引擎', () {
    late AppDatabase db;
    late StewardRepository repo;

    setUp(() {
      db = memoryDb();
      repo = StewardRepository(db);
    });
    tearDown(() async => db.close());

    test('席位邮箱写入、备份往返、演示数据包含邮箱', () async {
      final id = await repo.addClaudeTeam(
        account: 'team@example.com',
        seatCount: 5,
        seatEmails: const ['a@example.com', 'b@example.com'],
      );
      var snap = await repo.fetchSnapshot();
      final team = snap.teams.firstWhere((e) => e.id == id);
      expect(team.seatCount, 5);
      expect(decodeSeatEmails(team.seatEmails), ['a@example.com', 'b@example.com']);

      await repo.updateClaudeTeam(
        id: id,
        account: 'team@example.com',
        seatCount: 3,
        seatEmails: const ['a@example.com', 'b@example.com', 'c@example.com'],
      );
      snap = await repo.fetchSnapshot();
      expect(decodeSeatEmails(snap.teams.first.seatEmails), ['a@example.com', 'b@example.com', 'c@example.com'].sublist(0, 3));

      final json = snapshotToJson(snap);
      expect(json['version'], 4);
      final exported = (json['claudeTeams'] as List).first as Map;
      expect(exported['seatEmails'], ['a@example.com', 'b@example.com', 'c@example.com']);
      expect(exported['guid'], isNotEmpty);

      final other = memoryDb();
      addTearDown(other.close);
      final otherRepo = StewardRepository(other);
      await importBackup(otherRepo, json, replace: true);
      final restored = await otherRepo.fetchSnapshot();
      expect(decodeSeatEmails(restored.teams.first.seatEmails), ['a@example.com', 'b@example.com', 'c@example.com']);
      expect(restored.teams.first.guid, team.guid);

      await loadDemoData(repo, now: DateTime(2026, 11, 29));
      final demo = (await repo.fetchSnapshot()).teams;
      expect(demo.any((e) => decodeSeatEmails(e.seatEmails).isNotEmpty), isTrue);
    });

    test('同步引擎按 LWW 合并，较新删除生效，关联用 guid', () async {
      final cardId = await repo.addCreditCard(nickname: '卡A', fullNumber: '4242424242424242');
      final domainId = await repo.addDomain(name: 'a.com', creditCardId: cardId, expiryDate: '2027-01-01');
      await repo.addClaudeTeam(
        account: 't@a.com',
        seatCount: 2,
        seatEmails: const ['one@a.com'],
        domainId: domainId,
        creditCardId: cardId,
      );

      final engine = SyncEngine(repo);
      final records = await engine.exportRecords();
      expect(records.where((r) => r.entityType == SyncEntityType.claudeTeam).first.data['seatEmails'], ['one@a.com']);
      expect(records.where((r) => r.entityType == SyncEntityType.domain).first.data['creditCardGuid'], isNotEmpty);

      final other = memoryDb();
      addTearDown(other.close);
      final otherRepo = StewardRepository(other);
      final applied = await SyncEngine(otherRepo).applyIncoming(records);
      expect(applied.applied, greaterThanOrEqualTo(3));
      final snap = await otherRepo.fetchSnapshot();
      expect(snap.teams.first.account, 't@a.com');
      expect(snap.teams.first.domainId, snap.domains.first.id);
      expect(snap.domains.first.creditCardId, snap.cards.first.id);

      // 对端用更新的时间戳删除域名，本机旧值应被覆盖
      final domainGuid = snap.domains.first.guid;
      final farFuture = utcNow().add(const Duration(hours: 2));
      final del = await SyncEngine(repo).applyIncoming([
        SyncRecord(
          guid: domainGuid,
          entityType: SyncEntityType.domain,
          updatedAt: farFuture,
          deleted: true,
        ),
      ]);
      expect(del.deleted, 1);
      final after = await repo.fetchSnapshot();
      expect(after.domains, isEmpty);
      expect(after.teams.first.domainId, isNull);
    });
  });
}

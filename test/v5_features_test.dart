import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/clock.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/core/lww.dart';
import 'package:renewal_steward/core/seats.dart';
import 'package:renewal_steward/core/versioning.dart';
import 'package:renewal_steward/data/app_database.dart';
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

  test('估算不计入正账结余，加入的席位不进入自动估算', () async {
    final managed = await repo.addClaudeTeam(
      account: 'admin@example.com',
      fee: 100,
      currency: MoneyCurrency.usd,
      expiryDate: '2026-12-15',
      billingCycle: BillingCycle.monthly,
      isJoinedSeat: false,
    );
    await repo.addClaudeTeam(
      account: 'member@example.com',
      workspaceName: '外部工作区',
      fee: 200,
      currency: MoneyCurrency.usd,
      expiryDate: '2026-12-10',
      billingCycle: BillingCycle.monthly,
      isJoinedSeat: true,
    );
    await repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: 150,
      currency: MoneyCurrency.cny,
      date: '2026-12-01',
      category: LedgerCategories.teamSeat,
      linkedType: ResourceType.claudeTeam,
      linkedId: managed,
      isEstimate: false,
    );
    await repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: 80,
      currency: MoneyCurrency.cny,
      date: '2026-12-01',
      category: LedgerCategories.teamSeat,
      isEstimate: true,
    );
    final snap = await repo.fetchSnapshot();
    expect(snap.managedTeams, hasLength(1));
    expect(snap.joinedSeats, hasLength(1));
    expect(snap.joinedSeats.single.account, 'member@example.com');

    final billables = collectBillables(snap);
    expect(billables, hasLength(1));
    expect(billables.single.fee, 100);

    final upcoming = collectUpcoming(snap, windowDays: 14, from: DateTime(2026, 12, 1));
    expect(upcoming.any((e) => e.subtitle == '加入的席位'), isTrue);

    final summary = summarizeLedger(
      snap.ledger,
      rangeStart: DateTime(2026, 12, 1),
      rangeEnd: DateTime(2026, 12, 31),
    );
    expect(summary.expense[MoneyCurrency.cny], 150);
    expect(summary.estimateExpense[MoneyCurrency.cny], 80);
    expect(summary.estimateCount, 1);
    expect(summary.net[MoneyCurrency.cny], -150);
  });

  test('同步缺少 seatEmails 时不会把已有席位邮箱覆盖成空数组', () async {
    await repo.addClaudeTeam(
      account: 'admin@example.com',
      seatCount: 2,
      seatEmails: const ['one@example.com', 'two@example.com'],
    );
    final snap = await repo.fetchSnapshot();
    final team = snap.teams.single;
    expect(decodeSeatEmails(team.seatEmails), ['one@example.com', 'two@example.com']);

    final later = utcNow().add(const Duration(hours: 1));
    final applied = await SyncEngine(repo).applyIncoming([
      SyncRecord(
        guid: team.guid,
        entityType: SyncEntityType.claudeTeam,
        updatedAt: later,
        data: {
          'account': 'admin@example.com',
          'seatCount': 2,
          'notes': 'updated without emails',
          'createdAt': team.createdAt.toUtc().toIso8601String(),
        },
      ),
    ]);
    expect(applied.applied, 1);
    final after = await repo.fetchSnapshot();
    expect(
      decodeSeatEmails(after.teams.single.seatEmails),
      ['one@example.com', 'two@example.com'],
    );
    expect(after.teams.single.notes, 'updated without emails');
  });

  test('版本比较优先使用 versionCode，并可解析 Release 说明', () {
    final current = AppVersion(name: '1.4.1', code: 8);
    final next = AppVersion.parseLoose('v1.5.0\nversionName 1.5.0\nversionCode 9');
    expect(next.name, '1.5.0');
    expect(next.code, 9);
    expect(current.isOlderThan(next), isTrue);
    expect(AppVersion(name: '1.5.0', code: 9).isOlderThan(next), isFalse);
    expect(AppVersion.parseLoose('1.5.0+9').code, 9);
  });

  test('已用分类不能删除，只能停用', () async {
    final id = await repo.addLedgerCategory(name: '办公采购', appliesTo: CategoryApplies.expense);
    await repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: 20,
      currency: MoneyCurrency.cny,
      date: '2026-12-01',
      category: '办公采购',
      cadence: LedgerCadence.oneOff,
    );
    expect(await repo.categoryIsInUse('办公采购'), isTrue);
    await repo.updateLedgerCategory(id: id, isDisabled: true);
    final snap = await repo.fetchSnapshot();
    expect(snap.categories.where((c) => c.name == '办公采购').single.isDisabled, isTrue);
  });
}

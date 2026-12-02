import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/core/expiry.dart';
import 'package:renewal_steward/core/fx.dart';
import 'package:renewal_steward/core/subscriptions.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/backup.dart';
import 'package:renewal_steward/data/repository.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late StewardRepository repo;

  setUp(() {
    db = memoryDb();
    repo = StewardRepository(db);
  });

  tearDown(() => db.close());

  test('preset names include common services and allow custom queries', () {
    expect(presetSubscriptionNames, containsAll(['ChatGPT Plus', 'Grok', 'Cursor', 'GitHub Copilot', 'Claude Pro']));
    expect(suggestSubscriptionNames('chat'), contains('ChatGPT Plus'));
    expect(suggestSubscriptionNames('我的工具'), isEmpty);
  });

  test('active subscription with fee and expiry is included in spend estimate', () async {
    await repo.addSubscription(
      name: 'ChatGPT Plus',
      fee: 20,
      currency: MoneyCurrency.usd,
      billingCycle: BillingCycle.monthly,
      expiryDate: '2026-12-15',
    );
    await repo.addSubscription(
      name: '已停用',
      fee: 20,
      currency: MoneyCurrency.usd,
      billingCycle: BillingCycle.monthly,
      expiryDate: '2026-12-15',
      status: TeamStatus.disabled,
    );
    await repo.addSubscription(
      name: '无费用',
      expiryDate: '2026-12-15',
    );
    await repo.addSubscription(
      name: '无到期日',
      fee: 10,
      currency: MoneyCurrency.usd,
      billingCycle: BillingCycle.monthly,
    );

    final snap = await repo.fetchSnapshot();
    final estimate = SpendEstimate.fromBillables(
      collectBillables(snap),
      now: DateTime(2026, 12, 1),
    );
    expect(estimate.month[MoneyCurrency.usd], 20);
    expect(estimate.annualized[MoneyCurrency.usd], closeTo(20 * 12, 0.01));

    final asCny = FxTable.official.convertMap(estimate.month, MoneyCurrency.cny);
    expect(asCny, closeTo(20 * 6.7069, 1e-9));

    final groups = collectDashboardGroups(snap, from: DateTime(2026, 12, 1));
    final subGroup = groups.singleWhere((g) => g.type == ResourceType.subscription);
    expect(subGroup.items.map((e) => e.title).toList(), ['ChatGPT Plus', '无费用', '无到期日']);
    expect(subGroup.items.any((e) => e.title == '已停用'), isFalse);
    expect(subGroup.items.first.title, 'ChatGPT Plus'); // soonest expiry first; 无到期日 last
    expect(subGroup.items.last.title, '无到期日');
  });

  test('backup export includes subscriptions and old files without them still import', () async {
    await repo.addSubscription(
      name: 'Grok',
      account: 'me@example.com',
      fee: 30,
      currency: MoneyCurrency.usd,
      billingCycle: BillingCycle.monthly,
      expiryDate: '2027-01-01',
      notes: '自用',
    );
    final snap = await repo.fetchSnapshot();
    final json = snapshotToJson(snap);
    expect(json['version'], 4);
    expect((json['subscriptions'] as List).single['name'], 'Grok');
    expect((json['subscriptions'] as List).single['currency'], 'USD');

    final other = memoryDb();
    addTearDown(other.close);
    final otherRepo = StewardRepository(other);
    await importBackup(otherRepo, json, replace: true);
    final restored = await otherRepo.fetchSnapshot();
    expect(restored.subscriptions.single.name, 'Grok');
    expect(restored.subscriptions.single.account, 'me@example.com');
    expect(restored.subscriptions.single.fee, 30);
    expect(restored.subscriptions.single.expiryDate, '2027-01-01');

    final empty = memoryDb();
    addTearDown(empty.close);
    final emptyRepo = StewardRepository(empty);
    await importBackup(emptyRepo, {
      'app': backupAppId,
      'version': 3,
      'creditCards': [],
      'staticIps': [],
      'servers': [],
      'deployedApps': [],
      'domains': [],
      'claudeTeams': [],
      'ledgerEntries': [],
    }, replace: true);
    final imported = await emptyRepo.fetchSnapshot();
    expect(imported.subscriptions, isEmpty);
    expect(imported.teams, isEmpty);
  });
}

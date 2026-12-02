import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/dates.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/data/app_database.dart';
import 'package:renewal_steward/data/backup.dart';
import 'package:renewal_steward/data/demo_data.dart';
import 'package:renewal_steward/data/repository.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

void main() {
  late AppDatabase db;
  late StewardRepository repo;

  setUp(() {
    db = memoryDb();
    repo = StewardRepository(db);
  });

  tearDown(() async => db.close());

  test('wizard binds domain, card, ip and team', () async {
    final teamId = await repo.openClaudeTeamBundle(
      account: 'team@example.com',
      seatCount: 5,
      teamOpenedOn: '2026-11-01',
      teamExpiry: '2026-12-01',
      teamFee: 150,
      newCardNickname: '日常卡',
      newCardNumber: '4242424242424242',
      newDomainName: 'example.com',
      newDomainExpiry: '2027-11-01',
      newDomainFee: 12,
      newIpAddress: '203.0.113.10',
      newIpExpiry: '2027-01-01',
      newIpFee: 3,
      recordInitialExpenses: true,
    );
    final snap = await repo.fetchSnapshot();
    expect(teamId, isNonZero);
    expect(snap.teams, hasLength(1));
    expect(snap.cards, hasLength(1));
    expect(snap.cards.first.lastFour, '4242');
    expect(snap.cards.first.fullNumber, '4242424242424242');
    expect(snap.domains.first.name, 'example.com');
    expect(snap.ips.first.address, '203.0.113.10');
    expect(snap.teams.first.domainId, snap.domains.first.id);
    expect(snap.teams.first.creditCardId, snap.cards.first.id);
    expect(snap.teams.first.staticIpId, snap.ips.first.id);
    expect(snap.domains.first.creditCardId, snap.cards.first.id);
    expect(snap.ledger.where((e) => e.type == 'expense'), hasLength(3));
  });

  test('recordRenewal updates expiry and writes ledger', () async {
    final id = await repo.addDomain(
      name: 'renew.me',
      expiryDate: '2026-11-01',
      fee: 10,
      currency: MoneyCurrency.usd,
      billingCycle: BillingCycle.yearly,
    );
    await repo.recordRenewal(
      type: ResourceType.domain,
      id: id,
      newExpiry: '2027-11-01',
      writeLedger: true,
      amount: 10,
      currency: MoneyCurrency.usd,
    );
    final snap = await repo.fetchSnapshot();
    expect(snap.domains.first.expiryDate, '2027-11-01');
    expect(snap.ledger, hasLength(1));
    expect(snap.ledger.first.category, LedgerCategories.forRenewal(ResourceType.domain));
    expect(snap.ledger.first.linkedId, id);
  });

  test('deleting a card nulls foreign keys', () async {
    final card = await repo.addCreditCard(nickname: '卡', fullNumber: '4111111111111111');
    final domain = await repo.addDomain(name: 'a.com', creditCardId: card);
    await repo.deleteCreditCard(card);
    final snap = await repo.fetchSnapshot();
    expect(snap.cards, isEmpty);
    expect(snap.domainById(domain)!.creditCardId, isNull);
  });

  test('backup replace and merge keep associations', () async {
    await repo.openClaudeTeamBundle(
      account: 'a@x.com',
      teamOpenedOn: '2026-01-01',
      teamExpiry: '2026-02-01',
      newCardNickname: 'A卡',
      newCardNumber: '5555555555554444',
      newDomainName: 'a.com',
      recordInitialExpenses: false,
    );
    final first = await repo.fetchSnapshot();
    final json = snapshotToJson(first);

    final other = memoryDb();
    addTearDown(other.close);
    final otherRepo = StewardRepository(other);
    await importBackup(otherRepo, json, replace: true);
    var snap = await otherRepo.fetchSnapshot();
    expect(snap.teams.first.account, 'a@x.com');
    expect(snap.teams.first.domainId, snap.domains.first.id);
    expect(snap.cards.first.lastFour, '4444');

    await importBackup(otherRepo, json, replace: false);
    snap = await otherRepo.fetchSnapshot();
    expect(snap.domains, hasLength(2));
    expect(snap.teams, hasLength(2));
    expect(snap.teams.last.domainId, snap.domains.last.id);
    expect(snap.teams.last.domainId, isNot(snap.teams.first.domainId));
  });

  test('demo data can be loaded and removed without touching user rows', () async {
    final userDomain = await repo.addDomain(name: 'mine.com', expiryDate: formatIso(today()));
    await loadDemoData(repo, now: DateTime(2026, 11, 29));
    var snap = await repo.fetchSnapshot();
    expect(snap.domains.length, greaterThan(1));
    expect(snap.teams, isNotEmpty);
    await repo.deleteDemoRows();
    snap = await repo.fetchSnapshot();
    expect(snap.domains, hasLength(1));
    expect(snap.domains.first.id, userDomain);
    expect(snap.teams, isEmpty);
  });

  test('upcoming and ledger summary', () async {
    await loadDemoData(repo, now: DateTime(2026, 11, 29));
    final snap = await repo.fetchSnapshot();
    final upcoming = collectUpcoming(snap, windowDays: 30, from: DateTime(2026, 11, 29));
    expect(upcoming, isNotEmpty);
    expect(upcoming.any((e) => e.level == ExpiryLevel.expired), isTrue);
    final month = summarizeLedger(
      snap.ledger,
      rangeStart: DateTime(2026, 11, 1),
      rangeEnd: DateTime(2026, 11, 30),
    );
    expect(month.income.values.fold<double>(0, (a, b) => a + b), greaterThan(0));
    expect(month.expense.values.fold<double>(0, (a, b) => a + b), greaterThan(0));
  });

  test('deleting a server cascades deployed apps', () async {
    final sid = await repo.addServer(name: 'box');
    await repo.addDeployedApp(serverId: sid, name: 'web');
    await repo.deleteServer(sid);
    final snap = await repo.fetchSnapshot();
    expect(snap.servers, isEmpty);
    expect(snap.apps, isEmpty);
  });
  test('repository and backup keep CAD amounts', () async {
    final domainId = await repo.addDomain(
      name: 'novix.example',
      fee: 5,
      currency: MoneyCurrency.cad,
      expiryDate: '2026-12-31',
    );
    final ipId = await repo.addStaticIp(
      address: '203.0.113.20',
      fee: 5,
      currency: MoneyCurrency.cad,
    );
    await repo.addLedgerEntry(
      type: LedgerType.expense,
      amount: 5,
      currency: MoneyCurrency.cad,
      date: '2026-11-30',
      category: LedgerCategories.renewal,
      notes: 'Novix',
    );
    var snap = await repo.fetchSnapshot();
    expect(snap.domainById(domainId)!.currency, 'CAD');
    expect(snap.ipById(ipId)!.currency, 'CAD');
    expect(snap.domainById(domainId)!.fee, 5);
    expect(snap.ledger.single.currency, 'CAD');
    expect(snap.ledger.single.amount, 5);

    final json = snapshotToJson(snap);
    final exportedDomain = (json['domains'] as List).single as Map;
    final exportedIp = (json['staticIps'] as List).single as Map;
    final exportedLedger = (json['ledgerEntries'] as List).single as Map;
    expect(exportedDomain['currency'], 'CAD');
    expect(exportedIp['currency'], 'CAD');
    expect(exportedLedger['currency'], 'CAD');

    final other = memoryDb();
    addTearDown(other.close);
    final otherRepo = StewardRepository(other);
    await importBackup(otherRepo, json, replace: true);
    final restored = await otherRepo.fetchSnapshot();
    expect(restored.domains.single.currency, 'CAD');
    expect(restored.domains.single.fee, 5);
    expect(restored.ips.single.currency, 'CAD');
    expect(restored.ledger.single.currency, 'CAD');
    expect(restored.ledger.single.amount, 5);
    expect(MoneyCurrency.fromCode(restored.domains.single.currency), MoneyCurrency.cad);
  });

}

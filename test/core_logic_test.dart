import 'package:flutter_test/flutter_test.dart';
import 'package:renewal_steward/core/card_mask.dart';
import 'package:renewal_steward/core/dates.dart';
import 'package:renewal_steward/core/enums.dart';
import 'package:renewal_steward/core/expiry.dart';
import 'package:renewal_steward/core/fx.dart';
import 'package:renewal_steward/core/money.dart';
import 'package:renewal_steward/data/repository.dart';
import 'package:renewal_steward/core/pin.dart';

void main() {
  group('dates', () {
    test('parse and format iso', () {
      expect(formatIso(DateTime(2026, 11, 29)), '2026-11-29');
      expect(parseIsoDate('2026-11-29'), DateTime(2026, 11, 29));
      expect(parseIsoDate(''), null);
      expect(parseIsoDate(' 2026-01-02 '), DateTime(2026, 1, 2));
    });

    test('addMonths clamps end of month', () {
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(addMonths(DateTime(2026, 11, 29), 1), DateTime(2026, 12, 29));
      expect(addMonths(DateTime(2026, 1, 15), -1), DateTime(2025, 12, 15));
    });

    test('daysUntil', () {
      final from = DateTime(2026, 11, 29);
      expect(daysUntil(DateTime(2026, 11, 29), from: from), 0);
      expect(daysUntil(DateTime(2026, 12, 1), from: from), 2);
      expect(daysUntil(DateTime(2026, 11, 20), from: from), -9);
    });

    test('defaultRenewedExpiry advances past today', () {
      final from = DateTime(2026, 11, 29);
      final next = defaultRenewedExpiry(DateTime(2026, 10, 1), BillingCycle.monthly, from: from);
      expect(next.isAfter(from), isTrue);
      expect(defaultRenewedExpiry(DateTime(2027, 1, 15), BillingCycle.yearly, from: from), DateTime(2028, 1, 15));
    });

    test('billing dates in range counts monthly and yearly', () {
      final expiry = DateTime(2026, 11, 15);
      final monthly = countBillingsInRange(
        rangeStart: DateTime(2026, 11, 1),
        rangeEnd: DateTime(2026, 11, 30),
        expiry: expiry,
        cycle: BillingCycle.monthly,
      );
      expect(monthly, 1);
      final year = countBillingsInRange(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 12, 31),
        expiry: DateTime(2026, 6, 1),
        cycle: BillingCycle.yearly,
      );
      expect(year, 1);
      final months = countBillingsInRange(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 12, 31),
        expiry: DateTime(2026, 11, 15),
        cycle: BillingCycle.monthly,
      );
      expect(months, 12);
    });

    test('every 30 days counts from purchase datetime', () {
      final opened = DateTime(2026, 11, 30, 10, 39, 30);
      expect(addCycle(opened, BillingCycle.every30Days), DateTime(2026, 12, 30, 10, 39, 30));
      expect(
        currentPeriodEnd(opened, BillingCycle.every30Days, from: DateTime(2026, 12, 2, 22, 0)),
        DateTime(2026, 12, 30, 10, 39, 30),
      );
      // After the first period ends, inference steps to the next 30-day end.
      expect(
        currentPeriodEnd(
          DateTime(2026, 11, 5, 10, 35, 42),
          BillingCycle.every30Days,
          from: DateTime(2026, 12, 6, 12),
        ),
        DateTime(2027, 1, 4, 10, 35, 42),
      );
      final inRange = countBillingsInRange(
        rangeStart: DateTime(2026, 12, 1),
        rangeEnd: DateTime(2026, 12, 31),
        expiry: DateTime(2026, 12, 30, 10, 39, 30),
        cycle: BillingCycle.every30Days,
        openedOn: opened,
      );
      expect(inRange, 1);
    });

    test('resolvedExpiry keeps a stored date and infers only when empty', () {
      const opened = '2026-11-05 10:35:42';
      const stored = '2026-12-05 10:35:42';
      final from = DateTime(2026, 12, 6, 12);
      expect(
        resolvedExpiry(expiryDate: stored, openedOn: opened, billingCycle: 'every30Days', from: from),
        DateTime(2026, 12, 5, 10, 35, 42),
      );
      expect(
        expiryWasInferred(expiryDate: stored, openedOn: opened, billingCycle: 'every30Days', from: from),
        isFalse,
      );
      expect(
        resolvedExpiry(expiryDate: '', openedOn: opened, billingCycle: 'every30Days', from: DateTime(2026, 12, 2)),
        DateTime(2026, 12, 5, 10, 35, 42),
      );
      expect(
        expiryWasInferred(expiryDate: '', openedOn: opened, billingCycle: 'every30Days', from: DateTime(2026, 12, 2)),
        isTrue,
      );
      expect(
        resolvedExpiry(expiryDate: '', openedOn: opened, billingCycle: 'monthly', from: DateTime(2026, 12, 2)),
        isNull,
      );
      expect(parseDateTime('2026-11-30 10:39:30'), DateTime(2026, 11, 30, 10, 39, 30));
      expect(parseIsoDate('2026-11-30 10:39:30'), DateTime(2026, 11, 30));
    });
  });

  group('money and cards', () {
    test('parseMoney', () {
      expect(parseMoney('1,250.50'), 1250.5);
      expect(parseMoney('１，２５０'), 1250);
      expect(parseMoney(''), null);
    });

    test('formatMoney', () {
      expect(formatMoney(1500, MoneyCurrency.usd), contains('1,500'));
      expect(formatMoney(1500, MoneyCurrency.jpy), contains('1,500'));
      expect(formatMoney(1500, MoneyCurrency.jpy).contains('.'), isFalse);
      expect(formatMoney(5, MoneyCurrency.cad), contains('5.00'));
      expect(formatMoney(5, MoneyCurrency.cad), contains('CA'));
      expect(formatMoney(1234.5, MoneyCurrency.cad), contains('1,234.50'));
    });

    test('fromCode recognizes CAD and does not fall back to USD', () {
      expect(MoneyCurrency.fromCode('CAD'), MoneyCurrency.cad);
      expect(MoneyCurrency.fromCode('cad'), MoneyCurrency.cad);
      expect(MoneyCurrency.fromCode(' CAD '), MoneyCurrency.cad);
      expect(MoneyCurrency.fromCode('’CAD’'), MoneyCurrency.cad);
      expect(MoneyCurrency.fromCode('USD'), MoneyCurrency.usd);
      expect(MoneyCurrency.fromCode('JPY'), MoneyCurrency.jpy);
      expect(MoneyCurrency.fromCode('CNY'), MoneyCurrency.cny);
    });

    test('sortCurrencies is USD, JPY, CNY, CAD', () {
      expect(
        sortCurrencies([
          MoneyCurrency.cad,
          MoneyCurrency.cny,
          MoneyCurrency.usd,
          MoneyCurrency.jpy,
        ]),
        [
          MoneyCurrency.usd,
          MoneyCurrency.jpy,
          MoneyCurrency.cny,
          MoneyCurrency.cad,
        ],
      );
    });

    test('mask and last four', () {
      expect(lastFourOf('4242 4242 4242 4242'), '4242');
      expect(maskCardNumber(fullNumber: '4242424242424242'), '•••• •••• •••• 4242');
      expect(CardBrand.detect('4242424242424242'), CardBrand.visa);
      expect(CardBrand.detect('3530111333300000'), CardBrand.jcb);
      expect(CardBrand.detect('6222021234567890'), CardBrand.unionpay);
    });
  });

  group('pin and expiry', () {
    test('hash is stable and salt matters', () {
      const pin = '1234';
      final hash = hashPin(pin, 'abc');
      expect(verifyPin(pin: pin, salt: 'abc', hash: hash), isTrue);
      expect(verifyPin(pin: pin, salt: 'xyz', hash: hash), isFalse);
      expect(verifyPin(pin: '0000', salt: 'abc', hash: hash), isFalse);
      expect(isValidPin('1234'), isTrue);
      expect(isValidPin('12'), isFalse);
      expect(isValidPin('abcdef'), isFalse);
    });

    test('expiry levels', () {
      final from = DateTime(2026, 11, 29);
      expect(expiryLevelOf(DateTime(2026, 11, 20), from: from), ExpiryLevel.expired);
      expect(expiryLevelOf(DateTime(2026, 12, 2), from: from), ExpiryLevel.within7);
      expect(expiryLevelOf(DateTime(2026, 12, 20), from: from), ExpiryLevel.within30);
      expect(expiryLevelOf(DateTime(2027, 6, 1), from: from), ExpiryLevel.ok);
    });

    test('spend estimate groups by currency', () {
      final now = DateTime(2026, 11, 15);
      final estimate = SpendEstimate.fromBillables([
        Billable(fee: 150, currency: MoneyCurrency.usd, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
        Billable(fee: 48, currency: MoneyCurrency.usd, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 10)),
        Billable(fee: 10, currency: MoneyCurrency.usd, cycle: BillingCycle.yearly, expiry: DateTime(2027, 3, 1)),
        Billable(fee: 800, currency: MoneyCurrency.jpy, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 1)),
      ], now: now);
      expect(estimate.month[MoneyCurrency.usd], 198);
      expect(estimate.month[MoneyCurrency.jpy], 800);
      expect(estimate.year[MoneyCurrency.usd], closeTo(150 * 12 + 48 * 12 + 10, 0.01));
      expect(estimate.annualized[MoneyCurrency.usd], closeTo(150 * 12 + 48 * 12 + 10, 0.01));
    });

    test('spend estimate annualizes a 30-day cycle as 365/30 periods', () {
      final now = DateTime(2026, 12, 2);
      final estimate = SpendEstimate.fromBillables([
        Billable(
          fee: 3.5,
          currency: MoneyCurrency.usd,
          cycle: BillingCycle.every30Days,
          expiry: DateTime(2026, 12, 30, 10, 39, 30),
          openedOn: DateTime(2026, 11, 30, 10, 39, 30),
        ),
      ], now: now);
      expect(estimate.annualized[MoneyCurrency.usd], closeTo(3.5 * (365 / 30), 0.0001));
      expect(BillingCycle.every30Days.label, '每 30 天');
    });

    test('spend estimate keeps CAD separate from other currencies', () {
      final now = DateTime(2026, 11, 15);
      final estimate = SpendEstimate.fromBillables([
        Billable(fee: 5, currency: MoneyCurrency.cad, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
        Billable(fee: 3, currency: MoneyCurrency.usd, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
        Billable(fee: 100, currency: MoneyCurrency.cny, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
      ], now: now);
      expect(estimate.month[MoneyCurrency.cad], 5);
      expect(estimate.month[MoneyCurrency.usd], 3);
      expect(estimate.month[MoneyCurrency.cny], 100);
      expect(estimate.month.containsKey(MoneyCurrency.jpy), isFalse);
      expect(estimate.year[MoneyCurrency.cad], closeTo(5 * 12, 0.01));
      expect(estimate.annualized[MoneyCurrency.cad], closeTo(5 * 12, 0.01));
      expect(estimate.annualized[MoneyCurrency.usd], closeTo(3 * 12, 0.01));
      expect(estimate.annualized[MoneyCurrency.cny], closeTo(100 * 12, 0.01));
    });
  });

  group('display currency conversion', () {
    const fx = FxTable.official;

    test('official mid rates convert USD CAD JPY into CNY', () {
      expect(fx.cnyPer(MoneyCurrency.usd), 6.7069);
      expect(fx.cnyPer(MoneyCurrency.cad), 4.6788);
      expect(fx.convert(1, MoneyCurrency.usd, MoneyCurrency.cny), closeTo(6.7069, 1e-9));
      expect(fx.convert(1, MoneyCurrency.cad, MoneyCurrency.cny), closeTo(4.6788, 1e-9));
      expect(fx.convert(100, MoneyCurrency.jpy, MoneyCurrency.cny), closeTo(4.1921, 1e-9));
      expect(fx.convert(275, MoneyCurrency.usd, MoneyCurrency.cny), closeTo(275 * 6.7069, 1e-9));
      expect(fx.convert(6.7069, MoneyCurrency.cny, MoneyCurrency.usd), closeTo(1, 1e-9));
      expect(fx.convert(50, MoneyCurrency.usd, MoneyCurrency.usd), 50);
    });

    test('convertMap sums only after converting each currency', () {
      final amounts = {
        MoneyCurrency.usd: 275.0,
        MoneyCurrency.cny: 2800.0,
        MoneyCurrency.cad: 5.0,
      };
      final asCny = fx.convertMap(amounts, MoneyCurrency.cny);
      expect(asCny, closeTo(275 * 6.7069 + 2800 + 5 * 4.6788, 1e-9));
      final asUsd = fx.convertMap(amounts, MoneyCurrency.usd);
      expect(asUsd, closeTo(275 + 2800 / 6.7069 + 5 * 4.6788 / 6.7069, 1e-9));
      // The raw numbers must not be added together without conversion.
      expect(asCny, isNot(closeTo(275 + 2800 + 5, 1)));
    });

    test('profit and loss after conversion', () {
      final profit = convertLedgerTotals(
        income: {MoneyCurrency.cny: 2800},
        expense: {MoneyCurrency.usd: 275},
        display: MoneyCurrency.cny,
        fx: fx,
      );
      expect(profit.income, 2800);
      expect(profit.expense, closeTo(275 * 6.7069, 1e-9));
      expect(profit.profit, closeTo(2800 - 275 * 6.7069, 1e-9));
      expect(profit.profit, greaterThan(0));

      final loss = convertLedgerTotals(
        income: {MoneyCurrency.cny: 576},
        expense: {MoneyCurrency.usd: 275},
        display: MoneyCurrency.cny,
        fx: fx,
      );
      expect(loss.profit, closeTo(576 - 275 * 6.7069, 1e-9));
      expect(loss.profit, lessThan(0));
    });

    test('home spend estimate converts mixed currencies into one total', () {
      final now = DateTime(2026, 11, 15);
      final estimate = SpendEstimate.fromBillables([
        Billable(fee: 5, currency: MoneyCurrency.cad, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
        Billable(fee: 3, currency: MoneyCurrency.usd, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
        Billable(fee: 100, currency: MoneyCurrency.cny, cycle: BillingCycle.monthly, expiry: DateTime(2026, 11, 20)),
      ], now: now);
      final monthCny = fx.convertMap(estimate.month, MoneyCurrency.cny);
      expect(monthCny, closeTo(5 * 4.6788 + 3 * 6.7069 + 100, 1e-9));
    });

    test('dashboard category order is expiry soonest first, no date last', () {
      DashboardEntry item(String title, DateTime? expiry) => DashboardEntry(
        type: ResourceType.server,
        id: title.hashCode,
        title: title,
        expiry: expiry,
      );
      final from = DateTime(2026, 11, 30);
      final items = [
        item('later', DateTime(2027, 1, 1)),
        item('none', null),
        item('expired', DateTime(2026, 11, 1)),
        item('soon', DateTime(2026, 12, 10)),
      ];
      items.sort((a, b) => compareDashboardExpiry(a, b, from: from));
      expect(items.map((e) => e.title).toList(), ['expired', 'soon', 'later', 'none']);
      expect(isExpiryAttention(DateTime(2026, 12, 10), from: from), isTrue);
      expect(isExpiryAttention(DateTime(2026, 11, 1), from: from), isTrue);
      expect(isExpiryAttention(DateTime(2027, 6, 1), from: from), isFalse);
      expect(daysUntilLabel(DateTime(2026, 12, 12), from: from), '还有 12 天');
    });
  });
}

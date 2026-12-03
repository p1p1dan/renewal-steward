import 'package:material_ui/material_ui.dart';

import 'dates.dart';
import 'enums.dart';

ExpiryLevel expiryLevelOf(DateTime? expiry, {DateTime? from, int? windowDays}) {
  final days = daysUntil(expiry, from: from);
  if (days == null) return ExpiryLevel.none;
  if (days < 0) return ExpiryLevel.expired;
  if (windowDays != null) {
    if (days <= windowDays) {
      if (days <= 7) return ExpiryLevel.within7;
      if (days <= 15) return ExpiryLevel.within15;
      if (days <= 30) return ExpiryLevel.within30;
      return ExpiryLevel.within60;
    }
    return ExpiryLevel.ok;
  }
  if (days <= 7) return ExpiryLevel.within7;
  if (days <= 15) return ExpiryLevel.within15;
  if (days <= 30) return ExpiryLevel.within30;
  if (days <= 60) return ExpiryLevel.within60;
  return ExpiryLevel.ok;
}

bool isWithinWindow(DateTime? expiry, int windowDays, {DateTime? from}) {
  final days = daysUntil(expiry, from: from);
  if (days == null) return false;
  return days <= windowDays; // includes already-expired
}

/// Expired, due today, or due within [windowDays] (default 14).
bool isExpiryAttention(DateTime? expiry, {DateTime? from, int windowDays = 14}) {
  final days = daysUntil(expiry, from: from);
  if (days == null) return false;
  return days <= windowDays;
}

String daysUntilLabel(DateTime? expiry, {DateTime? from}) {
  final days = daysUntil(expiry, from: from);
  if (days == null) return '无到期日';
  if (days < 0) return '已逾期 ${-days} 天';
  if (days == 0) return '今天到期';
  if (days == 1) return '明天到期';
  return '还有 $days 天';
}

/// Remaining-time color. Only overdue and due-within-14 use semantic colors;
/// later dates use body-equivalent ink so "still plenty of time" is not green.
Color expiryColor(ExpiryLevel level, {required bool dark, int? days}) {
  const overdue = Color(0xFFB42318);
  const overdueDark = Color(0xFFE05A52);
  const due = Color(0xFFC45C26);
  const dueDark = Color(0xFFE08A4F);
  const type = Color(0xFF1A1D26);
  const typeDark = Color(0xFFE8ECF6);
  const muted = Color(0xFF5C6378);
  const mutedDark = Color(0xFF9AA3B8);
  if (days != null) {
    if (days < 0) return dark ? overdueDark : overdue;
    if (days <= 14) return dark ? dueDark : due;
    return dark ? typeDark : type;
  }
  return switch (level) {
    ExpiryLevel.expired => dark ? overdueDark : overdue,
    ExpiryLevel.within7 || ExpiryLevel.within15 => dark ? dueDark : due,
    ExpiryLevel.within30 || ExpiryLevel.within60 || ExpiryLevel.ok =>
      dark ? typeDark : type,
    ExpiryLevel.none => dark ? mutedDark : muted,
  };
}

class Billable {
  const Billable({
    required this.fee,
    required this.currency,
    required this.cycle,
    required this.expiry,
    this.openedOn,
  });

  final double fee;
  final MoneyCurrency currency;
  final BillingCycle cycle;
  final DateTime expiry;
  final DateTime? openedOn;
}

class SpendEstimate {
  const SpendEstimate({
    required this.month,
    required this.year,
    required this.annualized,
  });

  final Map<MoneyCurrency, double> month;
  final Map<MoneyCurrency, double> year;
  final Map<MoneyCurrency, double> annualized;

  static SpendEstimate fromBillables(Iterable<Billable> items, {DateTime? now}) {
    final origin = dateOnly(now ?? DateTime.now());
    final mStart = monthStart(origin);
    final mEnd = monthEnd(origin);
    final yStart = yearStart(origin);
    final yEnd = yearEnd(origin);
    final month = <MoneyCurrency, double>{};
    final year = <MoneyCurrency, double>{};
    final annualized = <MoneyCurrency, double>{};

    for (final item in items) {
      if (item.fee == 0) continue;
      final mCount = countBillingsInRange(
        rangeStart: mStart,
        rangeEnd: mEnd,
        expiry: item.expiry,
        cycle: item.cycle,
        openedOn: item.openedOn,
      );
      final yCount = countBillingsInRange(
        rangeStart: yStart,
        rangeEnd: yEnd,
        expiry: item.expiry,
        cycle: item.cycle,
        openedOn: item.openedOn,
      );
      month[item.currency] = (month[item.currency] ?? 0) + item.fee * mCount;
      year[item.currency] = (year[item.currency] ?? 0) + item.fee * yCount;
      annualized[item.currency] =
          (annualized[item.currency] ?? 0) + item.fee * item.cycle.periodsPerYear;
    }
    return SpendEstimate(month: month, year: year, annualized: annualized);
  }
}

class UpcomingItem {
  const UpcomingItem({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    required this.expiry,
    required this.level,
    this.fee,
    this.currency,
  });

  final ResourceType type;
  final int id;
  final String title;
  final String subtitle;
  final DateTime? expiry;
  final ExpiryLevel level;
  final double? fee;
  final MoneyCurrency? currency;
}

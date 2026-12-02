import 'enums.dart';

/// Calendar-date helpers. Expiry values are stored as `yyyy-MM-dd` so they
/// stay stable when the user travels across time zones.
final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime today() => dateOnly(DateTime.now());

String formatIso(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime? parseIsoDate(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final m = _iso.firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  final parsed = DateTime.tryParse(s);
  if (parsed == null) return null;
  return dateOnly(parsed);
}

/// Days from [from] (date-only) to [expiry]. Negative means already expired.
int? daysUntil(DateTime? expiry, {DateTime? from}) {
  if (expiry == null) return null;
  final start = dateOnly(from ?? DateTime.now());
  return dateOnly(expiry).difference(start).inDays;
}

DateTime addMonths(DateTime date, int months) {
  // Use a month index so negative offsets do not hit Dart's truncating ~/.
  final total = date.year * 12 + (date.month - 1) + months;
  final y = total ~/ 12;
  final m = total % 12 + 1;
  final lastDay = DateTime(y, m + 1, 0).day;
  final d = date.day <= lastDay ? date.day : lastDay;
  return DateTime(y, m, d);
}

DateTime addCycle(DateTime date, BillingCycle cycle, {int times = 1}) {
  return addMonths(date, cycle.months * times);
}

/// Next renewal date after recording a renewal of [currentExpiry].
/// If [currentExpiry] is in the past (or today), advance from today enough
/// times to land in the future; otherwise advance one cycle from the current
/// expiry (typical "renew before it lapses" case).
DateTime defaultRenewedExpiry(
  DateTime? currentExpiry,
  BillingCycle cycle, {
  DateTime? from,
}) {
  final start = dateOnly(from ?? DateTime.now());
  var next = addCycle(dateOnly(currentExpiry ?? start), cycle);
  var guard = 0;
  while (!next.isAfter(start) && guard < 48) {
    next = addCycle(next, cycle);
    guard++;
  }
  return next;
}

/// Inclusive calendar-date range walk of billing occurrences.
List<DateTime> billingDatesInRange({
  required DateTime rangeStart,
  required DateTime rangeEnd,
  required DateTime expiry,
  required BillingCycle cycle,
  DateTime? openedOn,
}) {
  final start = dateOnly(rangeStart);
  final end = dateOnly(rangeEnd);
  if (end.isBefore(start)) return const [];

  final opened = openedOn == null ? null : dateOnly(openedOn);
  var cursor = dateOnly(expiry);
  var guard = 0;
  while (cursor.isAfter(start) && guard < 80) {
    final prev = addMonths(cursor, -cycle.months);
    if (opened != null && prev.isBefore(opened)) break;
    cursor = prev;
    guard++;
  }

  final out = <DateTime>[];
  guard = 0;
  while (!cursor.isAfter(end) && guard < 80) {
    final afterOpen = opened == null || !cursor.isBefore(opened);
    if (!cursor.isBefore(start) && afterOpen) {
      out.add(cursor);
    }
    cursor = addCycle(cursor, cycle);
    guard++;
  }
  return out;
}

int countBillingsInRange({
  required DateTime rangeStart,
  required DateTime rangeEnd,
  required DateTime expiry,
  required BillingCycle cycle,
  DateTime? openedOn,
}) {
  return billingDatesInRange(
    rangeStart: rangeStart,
    rangeEnd: rangeEnd,
    expiry: expiry,
    cycle: cycle,
    openedOn: openedOn,
  ).length;
}

DateTime monthStart(DateTime d) => DateTime(d.year, d.month, 1);

DateTime monthEnd(DateTime d) => DateTime(d.year, d.month + 1, 0);

DateTime yearStart(DateTime d) => DateTime(d.year, 1, 1);

DateTime yearEnd(DateTime d) => DateTime(d.year, 12, 31);

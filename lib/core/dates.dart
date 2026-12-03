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
  final parsed = parseDateTime(raw);
  return parsed == null ? null : dateOnly(parsed);
}

/// Parse a stored date or date-time. Accepts `yyyy-MM-dd`,
/// `yyyy-MM-dd HH:mm:ss`, and ISO-8601 strings. Time is kept when present.
DateTime? parseDateTime(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  final m = _iso.firstMatch(s);
  if (m != null && s.length == 10) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  return DateTime.tryParse(s.contains('T') || s.contains('t') ? s : s.replaceFirst(' ', 'T'));
}

/// Add calendar days, keeping the wall-clock time.
DateTime addCalendarDays(DateTime date, int days) {
  return DateTime(
    date.year,
    date.month,
    date.day + days,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
    date.microsecond,
  );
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
  final days = cycle.fixedDays;
  if (days != null) return addCalendarDays(date, days * times);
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
    final prev = addCycle(cursor, cycle, times: -1);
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


/// Current (or next still-open) period end, counting [cycle] from [openedOn].
/// Already-passed period ends are skipped so the result is still in the future
/// relative to [from]. Used only when a stored expiry is missing.
DateTime currentPeriodEnd(DateTime openedOn, BillingCycle cycle, {DateTime? from}) {
  final now = from ?? DateTime.now();
  var end = addCycle(openedOn, cycle);
  var guard = 0;
  while (end.isBefore(now) && guard < 240) {
    end = addCycle(end, cycle);
    guard++;
  }
  return end;
}

/// Prefer a manually stored expiry. If it is empty and the cycle is counted in
/// fixed days (currently every 30 days) with [openedOn] set, infer the current
/// not-yet-passed period end. A stored expiry is never overwritten.
DateTime? resolvedExpiry({
  String? expiryDate,
  String? openedOn,
  String? billingCycle,
  DateTime? from,
}) {
  final explicit = parseDateTime(expiryDate);
  if (explicit != null) return explicit;
  final opened = parseDateTime(openedOn);
  if (opened == null) return null;
  if (billingCycle == null || billingCycle.trim().isEmpty) return null;
  final cycle = BillingCycle.fromName(billingCycle);
  if (cycle.name != billingCycle || cycle.fixedDays == null) return null;
  return currentPeriodEnd(opened, cycle, from: from);
}

/// True when [resolvedExpiry] had to infer a date because none was stored.
bool expiryWasInferred({
  String? expiryDate,
  String? openedOn,
  String? billingCycle,
  DateTime? from,
}) {
  if (parseDateTime(expiryDate) != null) return false;
  return resolvedExpiry(
        expiryDate: expiryDate,
        openedOn: openedOn,
        billingCycle: billingCycle,
        from: from,
      ) !=
      null;
}

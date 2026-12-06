import 'dart:convert';

/// 席位邮箱工具：席位数量是权威值；邮箱全部可选，已填数量可以少于席位数。

const int kMinSeatCount = 1;
const int kMaxSeatCount = 99;

int clampSeatCount(int? raw) {
  final n = raw ?? 1;
  if (n < kMinSeatCount) return kMinSeatCount;
  if (n > kMaxSeatCount) return kMaxSeatCount;
  return n;
}

List<String> decodeSeatEmails(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final e in decoded) (e == null ? '' : '$e').trim(),
    ];
  } catch (_) {
    return const [];
  }
}

/// 去掉末尾空邮箱，并截到 [seatCount] 以内。中间的空位保留（允许第 1、3 席有邮箱、第 2 席空着）。
List<String> normalizeSeatEmails(int seatCount, Iterable<String?> emails) {
  final count = clampSeatCount(seatCount);
  final cleaned = [for (final e in emails) (e ?? '').trim()];
  if (cleaned.length > count) {
    cleaned.removeRange(count, cleaned.length);
  }
  while (cleaned.isNotEmpty && cleaned.last.isEmpty) {
    cleaned.removeLast();
  }
  return cleaned;
}

String encodeSeatEmails(int seatCount, Iterable<String?> emails) {
  return jsonEncode(normalizeSeatEmails(seatCount, emails));
}

int filledSeatCount(Iterable<String?> emails) =>
    emails.where((e) => (e ?? '').trim().isNotEmpty).length;

/// 把列表对齐到 [seatCount] 个格子（编辑页用：增加则补空，减少则截断）。
List<String> alignSeatEmailSlots(int seatCount, Iterable<String?> emails) {
  final count = clampSeatCount(seatCount);
  final cleaned = [for (final e in emails) (e ?? '').trim()];
  if (cleaned.length >= count) return cleaned.sublist(0, count);
  return [...cleaned, ...List<String>.filled(count - cleaned.length, '')];
}

/// 若把席位减到 [newCount]，是否会丢掉已经填写的邮箱。
bool reducingWouldDropEmails(int newCount, Iterable<String?> emails) {
  final count = clampSeatCount(newCount);
  final list = [for (final e in emails) (e ?? '').trim()];
  if (list.length <= count) return false;
  return list.skip(count).any((e) => e.isNotEmpty);
}

int droppedFilledCount(int newCount, Iterable<String?> emails) {
  final count = clampSeatCount(newCount);
  final list = [for (final e in emails) (e ?? '').trim()];
  if (list.length <= count) return 0;
  return list.skip(count).where((e) => e.isNotEmpty).length;
}

/// Organization totals: prefer the premium/standard counters, falling back
/// to the legacy [seatCount] when both new fields are still zero.
int premiumSeatTotal({
  required int seatCount,
  required int premiumSeatCount,
  required int standardSeatCount,
}) {
  if (premiumSeatCount == 0 && standardSeatCount == 0) return seatCount;
  return premiumSeatCount;
}

int standardSeatTotal({required int standardSeatCount}) => standardSeatCount;

int organizationSeatTotal({
  required int seatCount,
  required int premiumSeatCount,
  required int standardSeatCount,
}) {
  final premium = premiumSeatTotal(
    seatCount: seatCount,
    premiumSeatCount: premiumSeatCount,
    standardSeatCount: standardSeatCount,
  );
  return premium + standardSeatCount;
}

String organizationSeatSummary({
  required int seatCount,
  required int premiumSeatCount,
  required int standardSeatCount,
}) {
  final premium = premiumSeatTotal(
    seatCount: seatCount,
    premiumSeatCount: premiumSeatCount,
    standardSeatCount: standardSeatCount,
  );
  final standard = standardSeatCount;
  if (premium == 0 && standard == 0) return '0 个席位';
  final parts = <String>[];
  if (premium > 0) parts.add('$premium 个高级席');
  if (standard > 0) parts.add('$standard 个标准席');
  return parts.join('，');
}

/// List-row summary: filled/total seats, plus premium/standard when present.
String seatUsageLine({
  required int seatCount,
  required int premiumSeatCount,
  required int standardSeatCount,
  required Iterable<String?> seatEmails,
}) {
  final total = organizationSeatTotal(
    seatCount: seatCount,
    premiumSeatCount: premiumSeatCount,
    standardSeatCount: standardSeatCount,
  );
  final filled = filledSeatCount(seatEmails);
  final usage = '席位 $filled/$total';
  final tier = organizationSeatSummary(
    seatCount: seatCount,
    premiumSeatCount: premiumSeatCount,
    standardSeatCount: standardSeatCount,
  );
  if (premiumSeatCount == 0 && standardSeatCount == 0) {
    return usage;
  }
  return '$usage · $tier';
}

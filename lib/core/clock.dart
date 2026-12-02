// UTC 时间工具。同步冲突比较一律按 UTC。
DateTime utcNow() => DateTime.now().toUtc();

String toUtcIso(DateTime dt) => dt.toUtc().toIso8601String();

DateTime? parseUtc(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value.toUtc();
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim())?.toUtc();
  }
  return null;
}

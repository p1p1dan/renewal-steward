
/// Compare app versions for in-app updates.
class AppVersion {
  const AppVersion({required this.name, required this.code});

  final String name;
  final int code;

  static AppVersion? tryParse({String? name, int? code, String? raw}) {
    var resolvedName = (name ?? '').trim();
    var resolvedCode = code;
    if (raw != null && raw.trim().isNotEmpty) {
      final parsed = parseLoose(raw);
      resolvedName = resolvedName.isEmpty ? parsed.name : resolvedName;
      resolvedCode ??= parsed.code == 0 ? null : parsed.code;
    }
    if (resolvedName.isEmpty && (resolvedCode == null || resolvedCode == 0)) {
      return null;
    }
    if (resolvedName.startsWith('v') || resolvedName.startsWith('V')) {
      resolvedName = resolvedName.substring(1);
    }
    return AppVersion(name: resolvedName, code: resolvedCode ?? 0);
  }

  /// Parse a tag, a "1.5.0+9" string, or loose "versionName 1.5.0 versionCode 9".
  static AppVersion parseLoose(String raw) {
    final text = raw.trim();
    final codeMatch = RegExp(r'versionCode\s*[:=]?\s*(\d+)', caseSensitive: false)
        .firstMatch(text);
    final nameMatch = RegExp(
      r'versionName\s*[:=]?\s*(v?\d+(?:\.\d+){0,3})',
      caseSensitive: false,
    ).firstMatch(text);
    final plus = RegExp(r'v?(\d+(?:\.\d+){0,3})\+(\d+)').firstMatch(text);
    final tag = RegExp(r'^v?(\d+(?:\.\d+){0,3})$').firstMatch(text);
    final name = nameMatch?.group(1) ?? plus?.group(1) ?? tag?.group(1) ?? '';
    final code = int.tryParse(codeMatch?.group(1) ?? plus?.group(2) ?? '0') ?? 0;
    return AppVersion(name: name, code: code);
  }

  /// Positive if [other] is newer than this.
  int compareTo(AppVersion other) {
    if (code > 0 && other.code > 0 && code != other.code) {
      return code.compareTo(other.code);
    }
    final a = _parts(name);
    final b = _parts(other.name);
    final n = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < n; i++) {
      final av = i < a.length ? a[i] : 0;
      final bv = i < b.length ? b[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    if (code != other.code) return code.compareTo(other.code);
    return 0;
  }

  bool isOlderThan(AppVersion other) => compareTo(other) < 0;

  static List<int> _parts(String name) {
    final cleaned = name.startsWith('v') || name.startsWith('V')
        ? name.substring(1)
        : name;
    if (cleaned.isEmpty) return const [0];
    return [
      for (final p in cleaned.split('.')) int.tryParse(p) ?? 0,
    ];
  }

  @override
  String toString() => code > 0 ? '$name+$code' : name;
}

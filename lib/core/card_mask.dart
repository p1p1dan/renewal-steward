/// Card-number helpers. Full PANs never leave the local database.
String digitsOnly(String? raw) {
  if (raw == null) return '';
  return raw.replaceAll(RegExp(r'\D'), '');
}

String lastFourOf(String? raw) {
  final d = digitsOnly(raw);
  if (d.isEmpty) return '';
  return d.length <= 4 ? d : d.substring(d.length - 4);
}

/// Groups digits as 4-4-4-4 (or 4-6-5 for Amex-length 15).
String groupCardNumber(String? raw) {
  final d = digitsOnly(raw);
  if (d.isEmpty) return '';
  if (d.length == 15) {
    final parts = <String>[];
    if (d.length >= 4) parts.add(d.substring(0, 4));
    if (d.length >= 10) {
      parts.add(d.substring(4, 10));
      parts.add(d.substring(10));
    } else if (d.length > 4) {
      parts.add(d.substring(4));
    }
    return parts.join(' ');
  }
  final buf = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && i % 4 == 0) buf.write(' ');
    buf.write(d[i]);
  }
  return buf.toString();
}

/// Masked display, e.g. `•••• •••• •••• 4242`.
String maskCardNumber({String? fullNumber, String? lastFour, int length = 16}) {
  final four = (lastFour ?? lastFourOf(fullNumber)).padLeft(4, '•');
  final visible = four.length > 4 ? four.substring(four.length - 4) : four;
  final d = digitsOnly(fullNumber);
  final total = d.isNotEmpty ? d.length : length;
  if (total == 15) {
    return '•••• •••••• •$visible';
  }
  final groups = ((total - 4) / 4).ceil().clamp(0, 6);
  final prefix = List.filled(groups, '••••').join(' ');
  if (prefix.isEmpty) return visible;
  return '$prefix $visible';
}

bool isPlausibleCardNumber(String? raw) {
  final d = digitsOnly(raw);
  return d.length >= 12 && d.length <= 19;
}

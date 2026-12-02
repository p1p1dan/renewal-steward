import 'dart:convert';

class DomainMailboxEntry {
  const DomainMailboxEntry({
    required this.email,
    this.assignee,
    this.notes = '',
    this.readonly = false,
  });

  final String email;
  final String? assignee;
  final String notes;
  final bool readonly;

  Map<String, dynamic> toJson() => {
        'email': email,
        if (assignee != null && assignee!.isNotEmpty) 'assignee': assignee,
        if (notes.isNotEmpty) 'notes': notes,
        if (readonly) 'readonly': true,
      };

  factory DomainMailboxEntry.fromJson(Map<String, dynamic> json) {
    return DomainMailboxEntry(
      email: '${json['email'] ?? ''}'.trim(),
      assignee: (json['assignee'] as String?)?.trim(),
      notes: '${json['notes'] ?? ''}'.trim(),
      readonly: json['readonly'] == true,
    );
  }
}

List<String> decodeNameservers(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const [];
  final text = raw.trim();
  try {
    final decoded = jsonDecode(text);
    if (decoded is List) {
      return [
        for (final e in decoded)
          (e == null ? '' : '$e').trim(),
      ].where((e) => e.isNotEmpty).toList();
    }
  } catch (_) {
    // plain text, one per line or comma-separated
  }
  return text
      .split(RegExp(r'[\s,;]+'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
}

String encodeNameservers(Iterable<String?> items) {
  final list = [
    for (final e in items)
      if ((e ?? '').trim().isNotEmpty) e!.trim(),
  ];
  return jsonEncode(list);
}

List<DomainMailboxEntry> decodeMailboxEmails(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    final out = <DomainMailboxEntry>[];
    for (final e in decoded) {
      if (e is Map) {
        final item = DomainMailboxEntry.fromJson(Map<String, dynamic>.from(e));
        if (item.email.isNotEmpty) out.add(item);
      } else if (e != null && '$e'.trim().isNotEmpty) {
        out.add(DomainMailboxEntry(email: '$e'.trim()));
      }
    }
    return out;
  } catch (_) {
    return const [];
  }
}

String encodeMailboxEmails(Iterable<DomainMailboxEntry> items) {
  return jsonEncode([
    for (final e in items)
      if (e.email.trim().isNotEmpty) e.toJson(),
  ]);
}

int? parsePort(Object? raw) {
  if (raw == null) return null;
  if (raw is int) {
    if (raw <= 0 || raw > 65535) return null;
    return raw;
  }
  if (raw is num) return parsePort(raw.toInt());
  final t = raw.toString().trim();
  if (t.isEmpty) return null;
  final n = int.tryParse(t);
  if (n == null || n <= 0 || n > 65535) return null;
  return n;
}

String maskSecret(String? value, {int visible = 0}) {
  final v = (value ?? '').trim();
  if (v.isEmpty) return '';
  if (v.length <= visible) return '•' * v.length;
  if (visible <= 0) return '••••••••';
  return '${v.substring(0, visible)}${'•' * (v.length - visible).clamp(4, 12)}';
}

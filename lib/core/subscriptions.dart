/// Common subscription display names offered when adding a record.
/// These are labels only; no prices, plans, or accounts are assumed.
library;

const presetSubscriptionNames = <String>[
  'ChatGPT',
  'ChatGPT Plus',
  'ChatGPT Pro',
  'Grok',
  'Grok Super',
  'Claude 个人',
  'Claude Pro',
  'Gemini',
  'Gemini Advanced',
  'GitHub Copilot',
  'Cursor',
  'Cursor Pro',
  'Perplexity',
  'Microsoft Copilot',
  'Midjourney',
  'Notion',
  'Adobe Creative Cloud',
  'Microsoft 365',
  'Google One',
  'iCloud+',
  'YouTube Premium',
  'Netflix',
  'Spotify',
  'Apple One',
  'X Premium',
];

List<String> suggestSubscriptionNames(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return List<String>.from(presetSubscriptionNames);
  final starts = <String>[];
  final contains = <String>[];
  for (final name in presetSubscriptionNames) {
    final lower = name.toLowerCase();
    if (lower == q) continue;
    if (lower.startsWith(q)) {
      starts.add(name);
    } else if (lower.contains(q)) {
      contains.add(name);
    }
  }
  return [...starts, ...contains];
}

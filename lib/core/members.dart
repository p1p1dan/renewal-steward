import 'dart:convert';

import '../data/app_database.dart';
import 'dates.dart';
import 'enums.dart';
import 'mailboxes.dart';
import 'seats.dart';

/// 成员卡片是现有记录上的同一份关系，不是另建的同步行。
///
/// - 已确认席位：邮箱在某个管理员团队的 `seatEmails` 里，来源就是这个团队。
/// - 外部成员：`isJoinedSeat` 记录，来源是工作区名称。管理员不在本应用里。
/// - 未绑定：域名已知邮箱或团队备注里的邮箱。不自动算进提到它的那个管理员。
enum MemberSource { managedTeam, externalWorkspace, unbound }

/// 到期日从哪来。外部成员没有管理员周期时保持 [none]，不编造日期。
enum MemberExpiryBasis {
  adminStoredExpiry,
  adminCycle,
  default30Days,
  explicitExternal,
  none,
}

class TeamMember {
  const TeamMember({
    required this.email,
    required this.source,
    required this.sourceLabel,
    required this.expiryBasis,
    this.teamId,
    this.ambiguousTeamIds = const [],
    this.joinedSeatId,
    this.invitedAt,
    this.invitedLabel,
    this.expiry,
  });

  final String email;
  final MemberSource source;
  final String sourceLabel;
  final MemberExpiryBasis expiryBasis;

  /// 唯一所属的管理员团队。多个团队同时写着这个邮箱时为空。
  final int? teamId;
  final List<int> ambiguousTeamIds;

  /// 同一邮箱若还有一条外部成员记录，留着供详情和流水使用，不另开一张卡片。
  final int? joinedSeatId;

  /// 邀请日，yyyy-MM-dd。手改的字段优先；否则来自备注里写明的日期。
  final String? invitedAt;

  /// 展示用。备注里的「7:22 AM PT」会留在这里，不会被改成别的时区。
  final String? invitedLabel;
  final DateTime? expiry;

  String? get inviteText => invitedLabel ?? invitedAt;

  bool get isUnbound => source == MemberSource.unbound;
}

class AdminPeriod {
  const AdminPeriod(this.date, this.basis);
  final DateTime? date;
  final MemberExpiryBasis basis;
}

final _emailPattern = RegExp(
  r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
);

/// 备注里写明的邀请时间。日期必有；时刻和时区有才保留，不补写。
final _noteInvitePattern = RegExp(
  r'邀请时间\s*[:：]\s*'
  r'(\d{4})-(\d{1,2})-(\d{1,2})'
  r'(?:[ T](\d{1,2}):(\d{2})\s*([AaPp][Mm])(?:\s+([A-Za-z]{2,5}))?)?',
);

class ShownInvite {
  const ShownInvite({required this.date, required this.label});

  /// yyyy-MM-dd，给日期选择器用。
  final String date;

  /// 展示文案。备注里带了时刻就保留原文，否则与 [date] 相同。
  final String label;
}

String normalizeMemberEmail(String raw) => raw.trim().toLowerCase();

String? canonicalInviteDate(Object? raw) {
  if (raw == null) return null;
  final parsed = parseIsoDate(raw.toString());
  if (parsed == null) return null;
  return formatIso(parsed);
}

Map<String, String> decodeInviteMap(String? raw) {
  if (raw == null || raw.trim().isEmpty) return {};
  try {
    return inviteMapFromDynamic(jsonDecode(raw));
  } catch (_) {
    return {};
  }
}

Map<String, String> inviteMapFromDynamic(dynamic raw) {
  if (raw is String) return decodeInviteMap(raw);
  if (raw is! Map) return {};
  final out = <String, String>{};
  raw.forEach((key, value) {
    final email = normalizeMemberEmail('$key');
    final date = canonicalInviteDate(value);
    if (email.contains('@') && date != null) out[email] = date;
  });
  return out;
}

String encodeInviteMap(Map<String, String> invites) {
  final out = <String, String>{};
  invites.forEach((key, value) {
    final email = normalizeMemberEmail(key);
    final date = canonicalInviteDate(value);
    if (email.contains('@') && date != null) out[email] = date;
  });
  final keys = out.keys.toList()..sort();
  return jsonEncode({for (final key in keys) key: out[key]});
}

String teamDisplayName(ClaudeTeam team) {
  final workspace = team.workspaceName.trim();
  if (workspace.isNotEmpty) return workspace;
  final account = team.account.trim();
  return account.isEmpty ? '团队' : account;
}

String memberPath(String email) =>
    '/joined/member?email=${Uri.encodeQueryComponent(normalizeMemberEmail(email))}';

/// 从正文里找邮箱，跳过 `scheme://用户:口令@主机` 这类 URL userinfo。
List<String> emailsInText(String text) {
  if (text.isEmpty) return const [];
  final lower = text.toLowerCase();
  final out = <String>[];
  for (final match in _emailPattern.allMatches(text)) {
    if (_isUrlUserinfo(lower, match.start, match.end)) continue;
    out.add(match.group(0)!);
  }
  return out;
}

bool _isUrlUserinfo(String lower, int start, int end) {
  final scheme = lower.lastIndexOf('://', start);
  if (scheme < 0) return false;
  final at = lower.indexOf('@', start);
  if (at < start || at >= end) return false;
  final userinfo = lower.substring(scheme + 3, at);
  if (userinfo.isEmpty) return false;
  if (userinfo.contains('@') ||
      userinfo.contains('/') ||
      userinfo.contains(RegExp(r'\s'))) {
    return false;
  }
  return true;
}

/// 只读取备注里已经写明的「邀请时间」。没有这几个字，或日期不成立，就返回空。
ShownInvite? inviteFromNotes(String? notes) {
  if (notes == null || notes.trim().isEmpty) return null;
  final match = _noteInvitePattern.firstMatch(notes);
  if (match == null) return null;
  final year = int.tryParse(match.group(1)!);
  final month = int.tryParse(match.group(2)!);
  final day = int.tryParse(match.group(3)!);
  if (year == null || month == null || day == null) return null;
  final checked = DateTime(year, month, day);
  if (checked.year != year || checked.month != month || checked.day != day) {
    return null;
  }
  final date = formatIso(checked);
  final hourRaw = match.group(4);
  if (hourRaw == null) return ShownInvite(date: date, label: date);
  final hour = int.tryParse(hourRaw);
  final minute = int.tryParse(match.group(5)!);
  if (hour == null ||
      minute == null ||
      hour < 1 ||
      hour > 12 ||
      minute < 0 ||
      minute > 59) {
    return ShownInvite(date: date, label: date);
  }
  final label = match
      .group(0)!
      .replaceFirst(RegExp(r'^邀请时间\s*[:：]\s*'), '')
      .trim();
  if (label.isEmpty) return ShownInvite(date: date, label: date);
  return ShownInvite(date: date, label: label);
}

bool isManagedAdminEmail(String email, Iterable<ClaudeTeam> teams) {
  final normalized = normalizeMemberEmail(email);
  if (!normalized.contains('@')) return false;
  for (final team in teams) {
    if (team.isJoinedSeat) continue;
    if (normalizeMemberEmail(team.account) == normalized) return true;
  }
  return false;
}

/// 推测出来的成员才排除。已经写进席位或外部成员记录的地址仍保留。
bool isInferredMemberExcluded({
  required String email,
  required Iterable<Subscription> subscriptions,
  required Iterable<StaticIp> ips,
}) {
  final normalized = normalizeMemberEmail(email);
  final at = normalized.indexOf('@');
  if (at <= 0 || at == normalized.length - 1) return true;
  final local = normalized.substring(0, at);
  final domain = normalized.substring(at + 1);
  if (local == 'info') return true;
  final gmail = domain == 'gmail.com' || domain == 'googlemail.com';
  if (gmail) {
    for (final sub in subscriptions) {
      if (normalizeMemberEmail(sub.account) == normalized) return true;
    }
  }
  for (final ip in ips) {
    final user = normalizeMemberEmail(ip.username);
    if (user.contains('@') && user == normalized) return true;
  }
  return false;
}

/// 有管理员填写的到期日就用它。没有的话跟开通日和计费周期走；
/// 周期是每月、每 30 天或没填时，默认按 30 天。更长的周期按管理员所选。
AdminPeriod adminAlignedExpiry(ClaudeTeam team, {DateTime? from}) {
  final explicit = parseDateTime(team.expiryDate);
  if (explicit != null) {
    return AdminPeriod(dateOnly(explicit), MemberExpiryBasis.adminStoredExpiry);
  }
  final opened = parseDateTime(team.openedOn);
  if (opened == null) {
    return const AdminPeriod(null, MemberExpiryBasis.none);
  }
  final name = team.billingCycle.trim();
  final cycle = name.isEmpty
      ? BillingCycle.every30Days
      : BillingCycle.fromName(name);
  final use30Days =
      name.isEmpty ||
      cycle == BillingCycle.monthly ||
      cycle == BillingCycle.every30Days;
  final used = use30Days ? BillingCycle.every30Days : cycle;
  return AdminPeriod(
    dateOnly(currentPeriodEnd(opened, used, from: from)),
    use30Days ? MemberExpiryBasis.default30Days : MemberExpiryBasis.adminCycle,
  );
}

List<String> filledSeatEmails(ClaudeTeam team) {
  return [
    for (final email in decodeSeatEmails(team.seatEmails))
      if (email.trim().isNotEmpty) email.trim(),
  ];
}

String memberExpiryText(TeamMember member) {
  final date = member.expiry == null ? null : formatIso(member.expiry!);
  if (date != null) {
    return switch (member.expiryBasis) {
      MemberExpiryBasis.adminStoredExpiry => '与管理员的到期日一致，$date 到期',
      MemberExpiryBasis.adminCycle => '按管理员的开通日和计费周期推算，$date 到期',
      MemberExpiryBasis.default30Days => '按管理员开通日起每 30 天计算，$date 到期',
      MemberExpiryBasis.explicitExternal => '$date 到期',
      MemberExpiryBasis.none => '$date 到期',
    };
  }
  if (member.ambiguousTeamIds.length > 1) {
    return '这个邮箱同时出现在多个团队的席位里。选定所属团队后，到期日跟该管理员的周期一致。';
  }
  return switch (member.source) {
    MemberSource.externalWorkspace => '未填写到期日。这个成员的管理员不在本应用里，不会编造到期日。',
    MemberSource.unbound => '未绑定团队，没有到期日。',
    MemberSource.managedTeam => '管理员还没有开通日或到期日，所以这个成员也没有到期日。',
  };
}

List<TeamMember> collectTeamMembers({
  required List<ClaudeTeam> teams,
  required List<Domain> domains,
  required List<Subscription> subscriptions,
  required List<StaticIp> ips,
  DateTime? from,
}) {
  final managed = [
    for (final team in teams)
      if (!team.isJoinedSeat) team,
  ];
  final joinedByEmail = <String, ClaudeTeam>{};
  for (final team in teams) {
    if (!team.isJoinedSeat) continue;
    final email = normalizeMemberEmail(team.account);
    if (!email.contains('@')) continue;
    joinedByEmail.putIfAbsent(email, () => team);
  }

  final ownersOf = <String, List<ClaudeTeam>>{};
  final displayEmail = <String, String>{};
  for (final team in managed) {
    for (final raw in filledSeatEmails(team)) {
      final email = normalizeMemberEmail(raw);
      if (!email.contains('@')) continue;
      if (isManagedAdminEmail(email, managed)) continue;
      displayEmail.putIfAbsent(email, () => email);
      ownersOf.putIfAbsent(email, () => []).add(team);
    }
  }

  final ordered = <String>[...ownersOf.keys];

  void addLoose(String raw, {bool trusted = false}) {
    final email = normalizeMemberEmail(raw);
    if (!email.contains('@')) return;
    if (ownersOf.containsKey(email) || ordered.contains(email)) return;
    if (isManagedAdminEmail(email, managed)) return;
    if (!trusted &&
        isInferredMemberExcluded(
          email: email,
          subscriptions: subscriptions,
          ips: ips,
        )) {
      return;
    }
    displayEmail[email] = email;
    ordered.add(email);
  }

  for (final team in joinedByEmail.values) {
    addLoose(team.account, trusted: true);
  }

  for (final domain in domains) {
    final linked = teams.any((team) => team.domainId == domain.id);
    for (final box in decodeMailboxEmails(domain.mailboxEmails)) {
      if (!_mailboxLooksRelated(box, linked: linked)) continue;
      addLoose(box.email);
    }
  }

  for (final team in managed) {
    for (final email in emailsInText(team.notes)) {
      addLoose(email);
    }
  }

  return [
    for (final email in ordered)
      _buildMember(
        email: displayEmail[email] ?? email,
        owners: ownersOf[email] ?? const [],
        joined: joinedByEmail[email],
        teams: teams,
        domains: domains,
        from: from,
      ),
  ];
}

bool _mailboxLooksRelated(DomainMailboxEntry entry, {required bool linked}) {
  if (linked) return true;
  final hint = '${entry.assignee ?? ''} ${entry.notes}'.toLowerCase();
  return hint.contains('claude') ||
      hint.contains('team') ||
      hint.contains('团队') ||
      hint.contains('席位') ||
      hint.contains('成员');
}

TeamMember _buildMember({
  required String email,
  required List<ClaudeTeam> owners,
  required ClaudeTeam? joined,
  required List<ClaudeTeam> teams,
  required List<Domain> domains,
  DateTime? from,
}) {
  final shownInvite = _inviteFor(
    email: email,
    owners: owners,
    joined: joined,
    teams: teams,
    domains: domains,
  );
  if (owners.length == 1) {
    final period = adminAlignedExpiry(owners.single, from: from);
    return TeamMember(
      email: email,
      source: MemberSource.managedTeam,
      sourceLabel: teamDisplayName(owners.single),
      expiryBasis: period.basis,
      teamId: owners.single.id,
      joinedSeatId: joined?.id,
      invitedAt: shownInvite?.date,
      invitedLabel: shownInvite?.label,
      expiry: period.date,
    );
  }
  if (owners.length > 1) {
    final ids = [for (final team in owners) team.id]..sort();
    return TeamMember(
      email: email,
      source: MemberSource.managedTeam,
      sourceLabel: '多个团队',
      expiryBasis: MemberExpiryBasis.none,
      ambiguousTeamIds: ids,
      joinedSeatId: joined?.id,
      invitedAt: shownInvite?.date,
      invitedLabel: shownInvite?.label,
    );
  }
  if (joined != null) {
    final explicit = parseDateTime(joined.expiryDate);
    final workspace = joined.workspaceName.trim();
    return TeamMember(
      email: email,
      source: MemberSource.externalWorkspace,
      sourceLabel: workspace.isEmpty ? '外部团队' : workspace,
      expiryBasis: explicit == null
          ? MemberExpiryBasis.none
          : MemberExpiryBasis.explicitExternal,
      joinedSeatId: joined.id,
      invitedAt: shownInvite?.date,
      invitedLabel: shownInvite?.label,
      expiry: explicit == null ? null : dateOnly(explicit),
    );
  }
  return TeamMember(
    email: email,
    source: MemberSource.unbound,
    sourceLabel: '未绑定',
    expiryBasis: MemberExpiryBasis.none,
    invitedAt: shownInvite?.date,
    invitedLabel: shownInvite?.label,
  );
}

ShownInvite? _inviteFor({
  required String email,
  required List<ClaudeTeam> owners,
  required ClaudeTeam? joined,
  required List<ClaudeTeam> teams,
  required List<Domain> domains,
}) {
  if (owners.length == 1) {
    final own = decodeInviteMap(owners.single.seatInvitedAt)[email];
    if (own != null) return ShownInvite(date: own, label: own);
  }
  if (joined != null) {
    final own = canonicalInviteDate(joined.invitedAt);
    if (own != null) return ShownInvite(date: own, label: own);
    final fromNotes = inviteFromNotes(joined.notes);
    if (fromNotes != null) return fromNotes;
  }
  final ranked = <(DateTime, String)>[];
  void consider(DateTime at, String? raw) {
    final date = canonicalInviteDate(raw);
    if (date != null) ranked.add((at, date));
  }

  for (final team in owners) {
    consider(team.updatedAt, decodeInviteMap(team.seatInvitedAt)[email]);
  }
  for (final domain in domains) {
    consider(domain.updatedAt, decodeInviteMap(domain.mailboxInvites)[email]);
  }
  for (final team in teams) {
    if (team.isJoinedSeat) continue;
    consider(team.updatedAt, decodeInviteMap(team.notedMemberInvites)[email]);
    if (!owners.contains(team)) {
      consider(team.updatedAt, decodeInviteMap(team.seatInvitedAt)[email]);
    }
  }
  if (ranked.isEmpty) return null;
  ranked.sort((a, b) {
    final byTime = b.$1.compareTo(a.$1);
    if (byTime != 0) return byTime;
    return a.$2.compareTo(b.$2);
  });
  final date = ranked.first.$2;
  return ShownInvite(date: date, label: date);
}

TeamMember? memberByEmail(Iterable<TeamMember> members, String email) {
  final normalized = normalizeMemberEmail(email);
  for (final member in members) {
    if (member.email == normalized) return member;
  }
  return null;
}

/// 「我的子号」的展示分组。只整理已经算好的 [TeamMember]，不改席位或同步数据。
enum MemberGroupKind { managedTeam, externalWorkspace, ambiguous, unbound }

class MemberGroup {
  const MemberGroup({
    required this.kind,
    required this.key,
    required this.title,
    required this.members,
    this.teamId,
    this.adminAccount,
  });

  final MemberGroupKind kind;

  /// 同一组在界面上展开、收起时用的稳定键。
  final String key;
  final String title;
  final List<TeamMember> members;

  /// 唯一所属的管理员团队。外部团队、多个团队和未绑定为空。
  final int? teamId;

  /// 管理员账户。只有 [MemberGroupKind.managedTeam] 会填。
  final String? adminAccount;

  int get memberCount => members.length;

  String get countLabel => '$memberCount 名成员';

  /// 收起时标题下面的一行，说明管理员是谁，或为什么单独成组。
  String get roleLine {
    switch (kind) {
      case MemberGroupKind.managedTeam:
        final admin = adminAccount?.trim() ?? '';
        if (admin.isEmpty || admin == title) return '管理员';
        return '管理员 $admin';
      case MemberGroupKind.externalWorkspace:
        return '管理员不在本应用';
      case MemberGroupKind.ambiguous:
        return '同时出现在多个团队';
      case MemberGroupKind.unbound:
        return '尚未绑定团队';
    }
  }
}

/// 按所属团队把成员收成抽屉。
///
/// - 只属于一个管理员团队的，按那个团队成组。标题是工作区名，没有就用管理员账户。
/// - 本人作为成员加入、管理员不在本应用的，按工作区成组。
/// - 同一个邮箱写在多个团队席位里的，归入「多个团队」。
/// - 来源不明、还没绑定的，归入「未绑定」，并且总是放在最后。
///
/// 有到期日的组按最早的到期日排在前面。不改 [members] 的顺序，也不改成员归属。
List<MemberGroup> groupTeamMembers(
  Iterable<TeamMember> members, {
  required Iterable<ClaudeTeam> teams,
}) {
  final byId = {for (final team in teams) team.id: team};
  final managed = <int, List<TeamMember>>{};
  final external = <String, List<TeamMember>>{};
  final ambiguous = <TeamMember>[];
  final unbound = <TeamMember>[];

  for (final member in members) {
    switch (member.source) {
      case MemberSource.managedTeam:
        final teamId = member.teamId;
        if (teamId == null) {
          ambiguous.add(member);
        } else {
          managed.putIfAbsent(teamId, () => []).add(member);
        }
      case MemberSource.externalWorkspace:
        final label = member.sourceLabel.trim().isEmpty
            ? '外部团队'
            : member.sourceLabel.trim();
        external.putIfAbsent(label, () => []).add(member);
      case MemberSource.unbound:
        unbound.add(member);
    }
  }

  final primary = <MemberGroup>[
    for (final entry in managed.entries)
      _managedGroup(entry.key, entry.value, byId[entry.key]),
    for (final entry in external.entries)
      MemberGroup(
        kind: MemberGroupKind.externalWorkspace,
        key: 'workspace:${entry.key}',
        title: entry.key,
        members: _sortedMembers(entry.value),
      ),
  ]..sort(_comparePrimaryGroups);

  return [
    ...primary,
    if (ambiguous.isNotEmpty)
      MemberGroup(
        kind: MemberGroupKind.ambiguous,
        key: 'ambiguous',
        title: '多个团队',
        members: _sortedMembers(ambiguous),
      ),
    if (unbound.isNotEmpty)
      MemberGroup(
        kind: MemberGroupKind.unbound,
        key: 'unbound',
        title: '未绑定',
        members: _sortedMembers(unbound),
      ),
  ];
}

MemberGroup _managedGroup(
  int teamId,
  List<TeamMember> members,
  ClaudeTeam? team,
) {
  final account = team?.account.trim() ?? '';
  return MemberGroup(
    kind: MemberGroupKind.managedTeam,
    key: 'team:$teamId',
    title: team == null ? '团队' : teamDisplayName(team),
    members: _sortedMembers(members),
    teamId: teamId,
    adminAccount: account.isEmpty ? null : account,
  );
}

List<TeamMember> _sortedMembers(List<TeamMember> members) {
  return [...members]..sort(_compareMembers);
}

int _compareMembers(TeamMember a, TeamMember b) {
  final byDate = _sortExpiry(a).compareTo(_sortExpiry(b));
  if (byDate != 0) return byDate;
  return a.email.compareTo(b.email);
}

int _comparePrimaryGroups(MemberGroup a, MemberGroup b) {
  final byDate = _earliestExpiry(a.members)
      .compareTo(_earliestExpiry(b.members));
  if (byDate != 0) return byDate;
  final byTitle = a.title.compareTo(b.title);
  if (byTitle != 0) return byTitle;
  return a.key.compareTo(b.key);
}

DateTime _sortExpiry(TeamMember member) => member.expiry ?? DateTime(9999);

DateTime _earliestExpiry(List<TeamMember> members) {
  var best = DateTime(9999);
  for (final member in members) {
    final expiry = member.expiry;
    if (expiry != null && expiry.isBefore(best)) best = expiry;
  }
  return best;
}

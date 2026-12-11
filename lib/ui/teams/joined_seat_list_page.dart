import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/enums.dart';
import '../../core/members.dart';
import '../../data/repository.dart';
import '../../providers.dart';
import '../../services/settings.dart';
import '../../theme/app_theme.dart';
import '../widgets/content_width.dart';
import '../widgets/empty_state.dart';
import '../widgets/placeholders.dart';
import '../widgets/resource_card.dart';

/// 成员按团队收成抽屉。默认全部收起，避免把每张成员卡片平铺出来。
class JoinedSeatListPage extends ConsumerStatefulWidget {
  const JoinedSeatListPage({super.key});

  @override
  ConsumerState<JoinedSeatListPage> createState() => _JoinedSeatListPageState();
}

class _JoinedSeatListPageState extends ConsumerState<JoinedSeatListPage> {
  final _open = <String>{};

  void _toggle(String key) {
    setState(() {
      if (_open.contains(key)) {
        _open.remove(key);
      } else {
        _open.add(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(snapshotProvider);
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的子号'),
        actions: [
          TextButton(
            onPressed: () => context.push('/joined/new'),
            child: const Text('添加'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const ListPlaceholder(),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (data) {
          final groups = groupTeamMembers(data.members, teams: data.teams);
          if (groups.isEmpty) {
            return EmptyState(
              icon: Icons.person_outline,
              title: '还没有成员',
              message:
                  '团队席位里的成员、以成员身份加入的外部团队，以及还没绑定团队的相关邮箱，都会出现在这里。管理员在「我的团队」。',
              actionLabel: '添加子号',
              onAction: () => context.push('/joined/new'),
            );
          }
          final phone = MediaQuery.sizeOf(context).width < kMediumBreakpoint;
          final style = AppStyle.of(context);
          final gap = (phone ? 10.0 : 12.0) + (style.sticker ? 4 : 0);
          return ContentWidth(
            maxWidth: 960,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                for (var i = 0; i < groups.length; i++) ...[
                  if (i > 0) SizedBox(height: gap),
                  MemberGroupDrawer(
                    group: groups[i],
                    expanded: _open.contains(groups[i].key),
                    onToggle: () => _toggle(groups[i].key),
                    cards: [
                      for (final member in groups[i].members)
                        _memberCard(context, data, settings, member),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

ResourceCardData _memberCard(
  BuildContext context,
  InventorySnapshot data,
  AppSettings settings,
  TeamMember member,
) {
  final fee = _externalFee(data, member);
  final invited = member.inviteText;
  return ResourceCardData(
    title: member.email,
    subtitle: invited == null || invited.isEmpty ? null : '邀请 $invited',
    expiry: member.expiry,
    fee: fee,
    currency: fee == null
        ? null
        : MoneyCurrency.fromCode(data.teamById(member.joinedSeatId)!.currency),
    display: settings.displayCurrency,
    fx: settings.fxTable,
    onTap: () => context.push(memberPath(member.email)),
  );
}

double? _externalFee(InventorySnapshot data, TeamMember member) {
  if (member.source != MemberSource.externalWorkspace ||
      member.joinedSeatId == null) {
    return null;
  }
  return data.teamById(member.joinedSeatId)?.fee;
}

class MemberGroupDrawer extends StatelessWidget {
  const MemberGroupDrawer({
    super.key,
    required this.group,
    required this.expanded,
    required this.onToggle,
    required this.cards,
  });

  final MemberGroup group;
  final bool expanded;
  final VoidCallback onToggle;
  final List<ResourceCardData> cards;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final phone = MediaQuery.sizeOf(context).width < kMediumBreakpoint;
    final radius = BorderRadius.circular(style.radiusLg);
    final card = Material(
      color: colors.surfaceRaised,
      elevation: style.sticker ? 0 : style.cardElevation,
      shadowColor: style.shadowColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.divider, width: style.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: expanded ? colors.tint : colors.surfaceRaised,
            child: InkWell(
              key: ValueKey('member-group-${group.key}'),
              onTap: onToggle,
              child: Semantics(
                expanded: expanded,
                child: _GroupHeader(
                  group: group,
                  expanded: expanded,
                  phone: phone,
                ),
              ),
            ),
          ),
          if (expanded) ...[
            Divider(
              height: style.borderWidth,
              thickness: style.borderWidth,
              color: colors.divider,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                phone ? 10 : 12,
                phone ? 10 : 12,
                phone ? 10 : 12,
                phone ? 10 : 12,
              ),
              child: _MemberCardWrap(cards: cards),
            ),
          ],
        ],
      ),
    );
    if (!style.sticker) return card;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.signal.withValues(alpha: 0.72),
            offset: const Offset(4, 5),
          ),
        ],
      ),
      child: card,
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.group,
    required this.expanded,
    required this.phone,
  });

  final MemberGroup group;
  final bool expanded;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final titleStyle = phone
        ? Theme.of(context).textTheme.titleSmall
        : Theme.of(context).textTheme.titleMedium;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: phone ? 12 : 16,
        vertical: style.compact ? 10 : (phone ? 12 : 14),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: phone ? 36 : 40,
              height: phone ? 36 : 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: expanded ? colors.surfaceRaised : colors.tint,
                borderRadius: BorderRadius.circular(style.radiusSm),
                border: Border.all(
                  color: colors.divider,
                  width: style.borderWidth,
                ),
              ),
              child: Icon(
                _iconFor(group.kind),
                size: phone ? 18 : 20,
                color: colors.ink,
              ),
            ),
          ),
          SizedBox(width: phone ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
                const SizedBox(height: 2),
                Text(
                  group.roleLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            group.countLabel,
            softWrap: false,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colors.body, fontWeight: FontWeight.w600),
          ),
          ExcludeSemantics(
            child: Icon(
              expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              color: colors.muted,
              size: phone ? 22 : 24,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _iconFor(MemberGroupKind kind) {
  return switch (kind) {
    MemberGroupKind.managedTeam => Icons.groups_outlined,
    MemberGroupKind.externalWorkspace => Icons.apartment_outlined,
    MemberGroupKind.ambiguous => Icons.call_split_outlined,
    MemberGroupKind.unbound => Icons.link_off_outlined,
  };
}

class _MemberCardWrap extends StatelessWidget {
  const _MemberCardWrap({required this.cards});

  final List<ResourceCardData> cards;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < kMediumBreakpoint;
    final gap = phone ? 8.0 : 10.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = cards.length > 1 && width >= 640 ? 2 : 1;
        final tile = columns == 1 ? width : (width - gap) / 2 - 0.1;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in cards)
              SizedBox(
                width: tile,
                child: ResourceCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

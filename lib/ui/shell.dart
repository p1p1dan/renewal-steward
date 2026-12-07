import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers.dart';
import '../theme/app_theme.dart';
import 'widgets/add_menu.dart';

const _destinations = <_Dest>[
  _Dest(Icons.space_dashboard_outlined, Icons.space_dashboard, '总览'),
  _Dest(Icons.inventory_2_outlined, Icons.inventory_2, '帐盘'),
  _Dest(Icons.receipt_long_outlined, Icons.receipt_long, '流水'),
  _Dest(Icons.person_outline, Icons.person, '我的'),
];

class _Dest {
  const _Dest(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _go(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = isWideLayout(context);
    final sync = ref.watch(syncUiProvider);
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final banner = sync.error == null
        ? null
        : Material(
            color: colors.overdue.withValues(alpha: 0.10),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      color: colors.overdue,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '同步出了问题，本地数据仍可读写。',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(settingsProvider.notifier).runSync(),
                      child: const Text('重试同步'),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(syncUiProvider.notifier).dismiss(),
                      child: const Text('关闭'),
                    ),
                  ],
                ),
              ),
            ),
          );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 248,
              child: Material(
                color: colors.deep,
                shape: style.sticker
                    ? Border(right: BorderSide(color: colors.divider, width: style.borderWidth))
                    : null,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: style.sticker
                                      ? colors.signal
                                      : colors.onDeep.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(style.radiusMd),
                                  border: style.sticker
                                      ? Border.all(color: colors.divider, width: style.borderWidth)
                                      : null,
                                ),
                                child: Icon(
                                  style.sticker
                                      ? Icons.sentiment_satisfied_alt_rounded
                                      : Icons.autorenew_rounded,
                                  color: style.sticker ? colors.body : colors.onDeep,
                                  size: 25,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '续费管家',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: colors.onDeep,
                                            fontSize: 18,
                                          ),
                                    ),
                                    Text(
                                      'RENEWAL STEWARD',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: colors.onDeep.withValues(
                                              alpha: 0.52,
                                            ),
                                            fontSize: 9,
                                            letterSpacing: 1.1,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 34),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '工作区',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.onDeep.withValues(alpha: 0.48),
                                  letterSpacing: 1.2,
                                ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < _destinations.length; i++)
                          _SideItem(
                            dest: _destinations[i],
                            selected: navigationShell.currentIndex == i,
                            onTap: () => _go(i),
                          ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FilledButton.icon(
                            onPressed: () => showAddMenu(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: style.sidebarAccent,
                              foregroundColor: style.onSidebarAccent,
                            ),
                            icon: const Icon(Icons.add, size: 20),
                            label: const Text('添加'),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: style.sticker
                                ? colors.tint
                                : colors.onDeep.withValues(alpha: 0.07),
                            borderRadius: BorderRadius.circular(style.radiusLg),
                            border: Border.all(
                              color: style.sticker
                                  ? colors.divider
                                  : colors.onDeep.withValues(alpha: 0.09),
                              width: style.borderWidth,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.shield_outlined,
                                color: style.sticker
                                    ? colors.ink
                                    : colors.onDeep.withValues(alpha: 0.82),
                                size: 22,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '本地优先',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(color: colors.onDeep),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '数据由你掌握，只有主动配置同步才会离开设备。',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colors.onDeep.withValues(
                                        alpha: 0.58,
                                      ),
                                      height: 1.55,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: colors.paper,
                child: Column(
                  children: [
                    ?banner,
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: kContentMaxWidth,
                          ),
                          child: navigationShell,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          ?banner,
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.divider, width: style.borderWidth)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _go,
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.dest,
    required this.selected,
    required this.onTap,
  });

  final _Dest dest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final foreground = selected
        ? (style.sticker ? colors.body : colors.onDeep)
        : colors.onDeep.withValues(alpha: 0.62);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(style.radiusMd),
          hoverColor: colors.onDeep.withValues(alpha: 0.07),
          child: AnimatedContainer(
            duration: kUiMotion,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: selected
                  ? (style.sticker ? colors.tint : colors.onDeep.withValues(alpha: 0.12))
                  : null,
              borderRadius: BorderRadius.circular(style.radiusMd),
              border: selected && style.sticker
                  ? Border.all(color: colors.divider, width: style.borderWidth)
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  selected ? dest.selectedIcon : dest.icon,
                  color: foreground,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Text(
                  dest.label,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: foreground),
                ),
                const Spacer(),
                if (selected)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colors.onDeep,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers.dart';
import '../theme/app_theme.dart';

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
    final banner = sync.error == null
        ? null
        : Material(
            color: AppColors.of(context).overdue.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '同步出了问题，本地数据仍可读写。',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.read(settingsProvider.notifier).runSync(),
                    child: const Text('重试同步'),
                  ),
                  TextButton(
                    onPressed: () => ref.read(syncUiProvider.notifier).dismiss(),
                    child: const Text('关闭'),
                  ),
                ],
              ),
            ),
          );

    if (wide) {
      final colors = AppColors.of(context);
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 220,
              child: Material(
                color: colors.surfaceRaised,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Text(
                          '续费管家',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      for (var i = 0; i < _destinations.length; i++)
                        _SideItem(
                          dest: _destinations[i],
                          selected: navigationShell.currentIndex == i,
                          onTap: () => _go(i),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            VerticalDivider(width: 1, color: colors.divider),
            Expanded(
              child: Column(
                children: [
                  if (banner != null) banner,
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          if (banner != null) banner,
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ListTile(
        selected: selected,
        leading: Icon(selected ? dest.selectedIcon : dest.icon),
        title: Text(dest.label),
        selectedColor: colors.ink,
        iconColor: selected ? colors.ink : colors.muted,
        textColor: selected ? colors.ink : colors.body,
        selectedTileColor: colors.ink.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onTap: onTap,
        minVerticalPadding: 14,
      ),
    );
  }
}

import 'dart:math' as math;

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

const _editorialMark = Color(0xFFE6C56E);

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
                    Icon(Icons.cloud_off_outlined, color: colors.overdue, size: 20),
                    const SizedBox(width: 10),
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
            ),
          );

    final page = Column(
      children: [
        ?banner,
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
              child: navigationShell,
            ),
          ),
        ),
      ],
    );

    if (wide && style.skin == AppSkin.swiss) {
      return Scaffold(
        backgroundColor: colors.paper,
        body: _SkinBackdrop(
          child: Column(
            children: [
              _SwissBar(
                currentIndex: navigationShell.currentIndex,
                onSelect: _go,
              ),
              Expanded(child: page),
            ],
          ),
        ),
      );
    }

    if (wide) {
      final compact = style.compact;
      return Scaffold(
        backgroundColor: colors.paper,
        body: _SkinBackdrop(
          child: Row(
            children: [
              _Sidebar(
                width: compact ? 84 : 248,
                compact: compact,
                currentIndex: navigationShell.currentIndex,
                onSelect: _go,
              ),
              Expanded(child: page),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.paper,
      body: _SkinBackdrop(child: page),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.divider, width: style.borderWidth)),
          boxShadow: style.sticker
              ? [BoxShadow(color: colors.signal.withValues(alpha: 0.45), offset: const Offset(0, -3))]
              : null,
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

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.width,
    required this.compact,
    required this.currentIndex,
    required this.onSelect,
  });

  final double width;
  final bool compact;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final sidebarColor = switch (style.skin) {
      AppSkin.glass => const Color(0xB8FFFFFF),
      AppSkin.sticker => colors.paper,
      _ => colors.deep,
    };
    return SizedBox(
      width: width,
      child: Material(
        color: sidebarColor,
        shape: Border(
          right: BorderSide(
            color: style.sticker || style.skin == AppSkin.glass ? colors.divider : const Color(0x00000000),
            width: style.sticker || style.skin == AppSkin.glass ? style.borderWidth : 0,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(compact ? 10 : 16, compact ? 18 : 24, compact ? 10 : 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Brand(compact: compact),
                SizedBox(height: compact ? 28 : 34),
                if (!compact)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '工作区',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.onDeep.withValues(alpha: 0.48),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                if (!compact) const SizedBox(height: 8),
                for (var i = 0; i < _destinations.length; i++)
                  _SideItem(
                    dest: _destinations[i],
                    selected: currentIndex == i,
                    compact: compact,
                    onTap: () => onSelect(i),
                  ),
                const SizedBox(height: 20),
                _AddButton(iconOnly: compact),
                const Spacer(),
                if (!compact) const _LocalNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final mark = _BrandMark(compact: compact);
    if (compact) return Center(child: mark);
    final titleColor = style.sticker ? colors.ink : colors.onDeep;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          mark,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '续费管家',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: titleColor,
                    fontSize: style.sticker ? 20 : 18,
                    fontWeight: style.sticker ? FontWeight.w900 : null,
                  ),
                ),
                Text(
                  'RENEWAL STEWARD',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: colors.onDeep.withValues(alpha: 0.52),
                    fontSize: 9,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    if (style.sticker) {
      return Transform.rotate(
        angle: -5 * math.pi / 180,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF6D56B),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(15),
              bottomLeft: Radius.circular(22),
            ),
            border: Border.all(color: colors.divider, width: style.borderWidth),
            boxShadow: [BoxShadow(color: colors.signal, offset: const Offset(3, 3))],
          ),
          child: Text(
            'R',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colors.body,
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
        ),
      );
    }
    final console = style.compact;
    return Container(
      width: compact ? 40 : 42,
      height: compact ? 40 : 42,
      decoration: BoxDecoration(
        color: console
            ? colors.surfaceRaised
            : (style.skin == AppSkin.glass ? colors.ink : colors.onDeep.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(console ? 9 : style.radiusMd),
        boxShadow: console
            ? [BoxShadow(color: style.sidebarAccent.withValues(alpha: 0.35), blurRadius: 16)]
            : style.skin == AppSkin.glass
                ? [BoxShadow(color: colors.ink.withValues(alpha: 0.22), blurRadius: 16, offset: const Offset(0, 8))]
                : null,
      ),
      child: Icon(
        Icons.autorenew_rounded,
        color: console
            ? style.sidebarAccent
            : (style.skin == AppSkin.glass ? colors.onInk : colors.onDeep),
        size: 24,
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.iconOnly});

  final bool iconOnly;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final radius = BorderRadius.circular(style.sticker ? 28 : (style.skin == AppSkin.swiss ? 0 : style.radiusMd));
    final shape = RoundedRectangleBorder(borderRadius: radius);
    final side = style.sticker ? BorderSide(color: colors.divider, width: style.borderWidth) : BorderSide.none;
    final button = iconOnly
        ? FilledButton(
            onPressed: () => showAddMenu(context),
            style: FilledButton.styleFrom(
              backgroundColor: style.sidebarAccent,
              foregroundColor: style.onSidebarAccent,
              elevation: 0,
              minimumSize: const Size(44, 44),
              padding: EdgeInsets.zero,
              shape: shape,
              side: side,
            ),
            child: const Icon(Icons.add, size: 22),
          )
        : FilledButton.icon(
            onPressed: () => showAddMenu(context),
            style: FilledButton.styleFrom(
              backgroundColor: style.sidebarAccent,
              foregroundColor: style.onSidebarAccent,
              elevation: 0,
              minimumSize: const Size(44, 48),
              shape: shape,
              side: side,
            ),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('添加'),
          );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: iconOnly ? 0 : 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: style.sticker
              ? [BoxShadow(color: colors.divider, offset: const Offset(3, 4))]
              : iconOnly
                  ? [BoxShadow(color: style.sidebarAccent.withValues(alpha: 0.35), blurRadius: 14)]
                  : null,
        ),
        child: button,
      ),
    );
  }
}

class _LocalNote extends StatelessWidget {
  const _LocalNote();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final foreground = style.sticker || style.skin == AppSkin.glass ? colors.body : colors.onDeep;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: style.sticker
            ? colors.tint
            : (style.skin == AppSkin.glass ? const Color(0x99FFFFFF) : colors.onDeep.withValues(alpha: 0.07)),
        borderRadius: BorderRadius.circular(style.radiusLg),
        border: Border.all(
          color: style.sticker || style.skin == AppSkin.glass
              ? colors.divider
              : colors.onDeep.withValues(alpha: 0.09),
          width: style.borderWidth,
        ),
        boxShadow: style.sticker
            ? [const BoxShadow(color: Color(0xFFD7C4F5), offset: Offset(3, 3))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            color: style.sticker ? colors.ink : (style.skin == AppSkin.editorial ? _editorialMark : foreground.withValues(alpha: 0.82)),
            size: 22,
          ),
          const SizedBox(height: 12),
          Text(
            '本地优先',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: foreground),
          ),
          const SizedBox(height: 4),
          Text(
            '数据由你掌握，只有主动配置同步才会离开设备。',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: foreground.withValues(alpha: 0.62),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwissBar extends StatelessWidget {
  const _SwissBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    return Material(
      color: colors.surfaceRaised,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider, width: style.borderWidth)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: 74,
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    color: colors.deep,
                    child: Icon(Icons.autorenew_rounded, color: colors.onDeep, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '续费管家',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        'RENEWAL STEWARD',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontSize: 8,
                          letterSpacing: 1.1,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  for (var i = 0; i < _destinations.length; i++)
                    _SwissItem(
                      dest: _destinations[i],
                      selected: currentIndex == i,
                      onTap: () => onSelect(i),
                    ),
                  const SizedBox(width: 12),
                  const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: _AddButton(iconOnly: false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwissItem extends StatelessWidget {
  const _SwissItem({required this.dest, required this.selected, required this.onTap});

  final _Dest dest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final foreground = selected ? style.onSidebarAccent : colors.body;
    return SizedBox(
      height: 74,
      child: InkWell(
      onTap: onTap,
      child: ColoredBox(
        color: selected ? style.sidebarAccent : const Color(0x00000000),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(selected ? dest.selectedIcon : dest.icon, color: foreground, size: 20),
              const SizedBox(width: 8),
              Text(
                dest.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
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

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.dest,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final _Dest dest;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final foreground = selected
        ? switch (style.skin) {
            AppSkin.sticker => colors.body,
            AppSkin.glass => colors.ink,
            _ => colors.onDeep,
          }
        : colors.onDeep.withValues(alpha: 0.62);
    final fill = selected
        ? switch (style.skin) {
            AppSkin.sticker => colors.tint,
            AppSkin.glass => colors.surfaceRaised,
            AppSkin.console => colors.tint,
            _ => colors.onDeep.withValues(alpha: 0.12),
          }
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: selected,
        label: compact ? dest.label : null,
        child: Tooltip(
          message: dest.label,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(style.radiusMd),
            hoverColor: colors.onDeep.withValues(alpha: 0.07),
            child: AnimatedContainer(
              duration: kUiMotion,
              padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 14, vertical: compact ? 12 : 13),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(style.radiusMd),
                border: selected && style.sticker
                    ? Border.all(color: colors.divider, width: style.borderWidth)
                    : selected && compact
                        ? Border(left: BorderSide(color: style.sidebarAccent, width: 2))
                        : null,
                boxShadow: selected && style.sticker
                    ? [BoxShadow(color: colors.divider, offset: const Offset(3, 3))]
                    : selected && style.skin == AppSkin.glass
                        ? [BoxShadow(color: colors.ink.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, 6))]
                        : null,
              ),
              child: compact
                  ? Icon(selected ? dest.selectedIcon : dest.icon, color: foreground, size: 22)
                  : Row(
                      children: [
                        if (selected && style.skin == AppSkin.editorial) ...[
                          Container(
                            width: 3,
                            height: 18,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: _editorialMark,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                        Icon(selected ? dest.selectedIcon : dest.icon, color: foreground, size: 22),
                        const SizedBox(width: 12),
                        Text(
                          dest.label,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: foreground),
                        ),
                        const Spacer(),
                        if (selected && style.skin == AppSkin.glass)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkinBackdrop extends StatelessWidget {
  const _SkinBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final skin = AppStyle.of(context).skin;
    return switch (skin) {
      AppSkin.console => ColoredBox(
        color: colors.paper,
        child: CustomPaint(
          painter: _GridPainter(colors.divider.withValues(alpha: 0.55)),
          child: child,
        ),
      ),
      AppSkin.glass => _GlassBackdrop(child: child),
      AppSkin.sticker => ColoredBox(
        color: colors.paper,
        child: CustomPaint(
          painter: const _DotPainter(),
          child: child,
        ),
      ),
      _ => ColoredBox(color: colors.paper, child: child),
    };
  }
}

class _GlassBackdrop extends StatelessWidget {
  const _GlassBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFE6E3F2)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(left: -80, top: -60, child: _Glow(color: Color(0xFF9FE0DA), size: 360)),
          const Positioned(right: -70, top: 140, child: _Glow(color: Color(0xFFF3B7E2), size: 340)),
          const Positioned(left: 160, bottom: -90, child: _Glow(color: Color(0xFFF8D7A8), size: 320)),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.9), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => oldDelegate.color != color;
}

class _DotPainter extends CustomPainter {
  const _DotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final pink = Paint()..color = const Color(0x52F5A9A2);
    final mint = Paint()..color = const Color(0x61B7E3C4);
    for (var y = 8.0; y < size.height; y += 32) {
      for (var x = 8.0; x < size.width; x += 32) {
        canvas.drawCircle(Offset(x, y), 1.5, pink);
        canvas.drawCircle(Offset(x + 16, y + 16), 1.5, mint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotPainter oldDelegate) => false;
}

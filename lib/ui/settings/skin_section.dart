import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../theme/app_theme.dart';

class SkinSection extends ConsumerWidget {
  const SkinSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider.select((s) => s.skin));
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 24),
          Text('界面皮肤', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '即时生效，保存在本机',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 460 ? 3 : 2;
              final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  for (final skin in AppSkin.values)
                    SizedBox(
                      width: width,
                      child: _SkinChoice(
                        skin: skin,
                        selected: selected == skin,
                        onTap: () => ref.read(settingsProvider.notifier).setSkin(skin),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SkinChoice extends StatelessWidget {
  const _SkinChoice({required this.skin, required this.selected, required this.onTap});

  final AppSkin skin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final currentColors = AppColors.of(context);
    final spec = appSkinSpec(skin);
    final style = spec.style(Brightness.light);
    return Semantics(
      button: true,
      selected: selected,
      label: '${skin.label}，${skin.description}',
      child: Tooltip(
        message: skin.description,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(style.radiusMd),
          child: AnimatedContainer(
            duration: kUiMotion,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: currentColors.surfaceRaised,
              border: Border.all(
                color: selected ? currentColors.ink : currentColors.divider,
                width: selected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(style.radiusMd),
              boxShadow: selected && style.sticker
                  ? [BoxShadow(color: currentColors.signal, offset: const Offset(3, 3))]
                  : null,
            ),
            child: Column(
              children: [
                _SkinPreview(skin: skin),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        skin.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle, size: 17, color: currentColors.ink)
                    else if (skin.fixedDark)
                      Icon(Icons.dark_mode_outlined, size: 15, color: currentColors.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkinPreview extends StatelessWidget {
  const _SkinPreview({required this.skin});

  final AppSkin skin;

  @override
  Widget build(BuildContext context) {
    final spec = appSkinSpec(skin);
    final colors = spec.colors(Brightness.light);
    final style = spec.style(Brightness.light);
    return SizedBox(
      height: 76,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(style.radiusSm),
        child: Container(
          decoration: BoxDecoration(
            color: colors.paper,
            border: Border.all(color: colors.divider, width: style.borderWidth / 1.5),
            borderRadius: BorderRadius.circular(style.radiusSm),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                padding: const EdgeInsets.all(5),
                color: colors.deep,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        color: style.sticker ? colors.signal : colors.onDeep.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(style.sticker ? 6 : 4),
                      ),
                      child: Icon(
                        style.sticker ? Icons.sentiment_satisfied_alt_rounded : Icons.autorenew_rounded,
                        size: 13,
                        color: colors.onDeep,
                      ),
                    ),
                    const SizedBox(height: 9),
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: i == 0 ? 18 : 14,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 5),
                        decoration: BoxDecoration(
                          color: i == 0 ? style.sidebarAccent : colors.onDeep.withValues(alpha: .35),
                          borderRadius: BorderRadius.circular(style.sticker ? 3 : 1),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.deep,
                            border: Border.all(color: colors.divider, width: style.borderWidth / 1.5),
                            borderRadius: BorderRadius.circular(style.radiusSm),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 7),
                              child: Container(
                                width: 36,
                                height: 5,
                                color: colors.onDeep.withValues(alpha: .75),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Row(
                          children: [
                            for (var i = 0; i < 2; i++)
                              Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: i == 0 ? 5 : 0),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceRaised,
                                    border: Border.all(color: colors.divider, width: style.borderWidth / 1.5),
                                    borderRadius: BorderRadius.circular(style.radiusSm),
                                  ),
                                  child: Center(
                                    child: style.sticker
                                        ? Icon(Icons.sentiment_satisfied_alt_rounded, size: 18, color: colors.body)
                                        : Container(width: 22, height: 4, color: colors.ink.withValues(alpha: .55)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../theme/app_theme.dart';
import 'remaining_time.dart';

/// Data for one resource in a list or card grid.
class ResourceCardData {
  const ResourceCardData({
    required this.title,
    this.subtitle,
    this.expiry,
    this.fee,
    this.currency,
    this.display,
    this.fx,
    this.onTap,
    this.showExpiry = true,
  });

  final String title;
  final String? subtitle;
  final DateTime? expiry;
  final double? fee;
  final MoneyCurrency? currency;
  final MoneyCurrency? display;
  final FxTable? fx;
  final VoidCallback? onTap;
  final bool showExpiry;
}

String? feeLabelOf(ResourceCardData item) {
  if (item.fee == null || item.currency == null) return null;
  if (item.display != null && item.fx != null) {
    final converted = item.fx!.convert(item.fee!, item.currency!, item.display!);
    return formatMoney(converted, item.display!, withCode: true);
  }
  return formatMoney(item.fee!, item.currency!);
}

/// A Material 3 card showing title, remaining time and fee at a glance.
class ResourceCard extends StatelessWidget {
  const ResourceCard({super.key, required this.item});

  final ResourceCardData item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final feeLine = feeLabelOf(item);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.maxHeight.isFinite;
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 112),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: bounded
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.subtitle != null && item.subtitle!.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.subtitle!.trim(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.muted,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                    if (!bounded) const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (feeLine != null)
                          Expanded(
                            child: Text(
                              feeLine,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontFeatures: kTabularFigures,
                              ),
                            ),
                          )
                        else
                          const Spacer(),
                        if (item.showExpiry)
                          RemainingTime(expiry: item.expiry)
                        else
                          Icon(Icons.chevron_right, color: colors.muted),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Wide screens: a card grid. Narrow screens: a single-column card stack.
class AdaptiveResourceCollection extends StatelessWidget {
  const AdaptiveResourceCollection({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 32),
    this.shrinkWrap = false,
    this.physics,
  });

  final List<ResourceCardData> items;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  static int columnsFor(double width) {
    if (width >= 1100) return 3;
    if (width >= 600) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final width = constraints.maxWidth;
        final columns = columnsFor(width);
        if (shrinkWrap) {
          final tileWidth = columns == 1
              ? width
              : (width - gap * (columns - 1)) / columns;
          return Padding(
            padding: padding,
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final item in items)
                  SizedBox(
                    width: tileWidth,
                    child: ResourceCard(item: item),
                  ),
              ],
            ),
          );
        }
        if (columns == 1) {
          return ListView.separated(
            padding: padding,
            physics: physics,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => ResourceCard(item: items[i]),
          );
        }
        return GridView.builder(
          padding: padding,
          physics: physics,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            childAspectRatio: 1.7,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) => ResourceCard(item: items[i]),
        );
      },
    );
  }
}

/// Surface card used on the dashboard for summary blocks.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: child,
        ),
      ),
    );
  }
}

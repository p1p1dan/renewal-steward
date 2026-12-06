import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../theme/app_theme.dart';
import 'expiry_badge.dart';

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
    final converted = item.fx!.convert(
      item.fee!,
      item.currency!,
      item.display!,
    );
    return formatMoney(converted, item.display!, withCode: true);
  }
  return formatMoney(item.fee!, item.currency!);
}

class ResourceCard extends StatelessWidget {
  const ResourceCard({super.key, required this.item});

  final ResourceCardData item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final feeLine = feeLabelOf(item);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.muted,
                    size: 18,
                  ),
                ],
              ),
              if (item.subtitle != null && item.subtitle!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.subtitle!.trim(),
                  style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (feeLine != null)
                    Expanded(
                      child: Text(
                        feeLine,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFeatures: kTabularFigures,
                          letterSpacing: -0.2,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else
                    const Spacer(),
                  if (item.showExpiry)
                    ExpiryBadge(expiry: item.expiry, compact: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdaptiveResourceCollection extends StatelessWidget {
  const AdaptiveResourceCollection({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
        const gap = 8.0;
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
            separatorBuilder: (_, _) => const SizedBox(height: 8),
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
            // Short card-rows on wide screens (~70px), not tall tiles.
            mainAxisExtent: 76,
          ),
          itemCount: items.length,
          itemBuilder: (context, i) => ResourceCard(item: items[i]),
        );
      },
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

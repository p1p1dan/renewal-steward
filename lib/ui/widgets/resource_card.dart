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
    final style = AppStyle.of(context);
    final phone = MediaQuery.sizeOf(context).width < kMediumBreakpoint;
    final feeLine = feeLabelOf(item);
    final card = Card(
      elevation: style.sticker ? 0 : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.maxHeight.isFinite;
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: phone ? 0 : (bounded ? 0 : 104)),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: phone ? 12 : 16,
                  vertical: phone ? 8 : 12,
                ),
                child: Column(
                  mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (style.sticker) ...[
                          Container(
                            width: phone ? 28 : 40,
                            height: phone ? 28 : 40,
                            decoration: BoxDecoration(
                              color: colors.tint,
                              border: Border.all(color: colors.divider, width: style.borderWidth),
                              borderRadius: BorderRadius.circular(style.radiusSm),
                            ),
                            child: Icon(
                              Icons.sentiment_satisfied_alt_rounded,
                              color: colors.body,
                              size: phone ? 16 : 24,
                            ),
                          ),
                          SizedBox(width: phone ? 8 : 12),
                        ],
                        Expanded(
                          child: Text(
                            item.title,
                            style: phone
                                ? Theme.of(context).textTheme.titleSmall
                                : Theme.of(context).textTheme.titleMedium,
                            maxLines: phone ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.muted,
                          size: phone ? 18 : 20,
                        ),
                      ],
                    ),
                    if (item.subtitle != null &&
                        item.subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle!.trim(),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.muted),
                        maxLines: phone ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (bounded) const Spacer() else SizedBox(height: phone ? 6 : 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (feeLine != null)
                          Expanded(
                            child: Text(
                              feeLine,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontFeatures: kTabularFigures,
                                    letterSpacing: -0.2,
                                  ),
                            ),
                          )
                        else
                          const Spacer(),
                        if (item.showExpiry)
                          ExpiryBadge(expiry: item.expiry, compact: true)
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: colors.muted,
                          ),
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
    if (!style.sticker) return card;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(style.radiusLg),
        boxShadow: [
          BoxShadow(color: colors.signal.withValues(alpha: 0.72), offset: const Offset(4, 5)),
        ],
      ),
      child: card,
    );
  }
}

class AdaptiveResourceCollection extends StatelessWidget {
  const AdaptiveResourceCollection({
    super.key,
    required this.items,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
        final phone = MediaQuery.sizeOf(context).width < kMediumBreakpoint;
        final gap = phone ? 8.0 : 14.0;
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
            separatorBuilder: (_, _) => SizedBox(height: gap),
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
            childAspectRatio: phone ? 2.4 : 1.75,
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
    this.padding = const EdgeInsets.all(20),
    this.gradient,
    this.radius,
    this.shadows,
    this.borderColor,
    this.topAccent,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;

  final Gradient? gradient;
  final BorderRadius? radius;
  final List<BoxShadow>? shadows;
  final Color? borderColor;
  final Color? topAccent;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final radius = this.radius ?? BorderRadius.circular(style.radiusLg);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: gradient == null ? (color ?? colors.surfaceRaised) : null,
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(color: borderColor ?? colors.divider, width: style.borderWidth),
            boxShadow: shadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (topAccent != null) Container(height: 3, color: topAccent),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );
  }
}

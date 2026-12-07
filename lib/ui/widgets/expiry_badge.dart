import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/expiry.dart';
import '../../theme/app_theme.dart';

/// Text-only remaining-time chip. No full-row color bars.
class ExpiryBadge extends StatelessWidget {
  const ExpiryBadge({super.key, required this.expiry, this.compact = false});

  final DateTime? expiry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    final days = daysUntil(expiry);
    final color = remainingTimeColor(days, colors);
    final label = compact
        ? daysUntilLabel(expiry)
        : '${daysUntilLabel(expiry)}${expiry == null ? '' : '  ${formatIso(expiry!)}'}';
    final attention = days != null && days <= 14;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 11,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: attention ? color.withValues(alpha: 0.10) : colors.tint,
        borderRadius: BorderRadius.circular(style.radiusSm),
        border: style.sticker
            ? Border.all(color: color.withValues(alpha: .72), width: style.borderWidth)
            : null,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontFeatures: kTabularFigures,
        ),
      ),
    );
  }
}

/// Kept for existing call sites; no longer paints a left attention bar.
class ExpiryBarCard extends StatelessWidget {
  const ExpiryBarCard({
    super.key,
    required this.child,
    required this.expiry,
    this.onTap,
  });

  final Widget child;
  final DateTime? expiry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surfaceRaised,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.divider)),
          ),
          child: child,
        ),
      ),
    );
  }
}

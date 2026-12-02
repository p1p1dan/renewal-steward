
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/expiry.dart';
import '../../theme/app_theme.dart';

/// Remaining time in the right column. Uses overdue / due / body colors only.
class RemainingTime extends StatelessWidget {
  const RemainingTime({
    super.key,
    required this.expiry,
    this.large = false,
    this.from,
  });

  final DateTime? expiry;
  final bool large;
  final DateTime? from;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final days = daysUntil(expiry, from: from);
    final color = remainingTimeColor(days, colors);
    final style = large
        ? Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontFeatures: kTabularFigures,
          )
        : Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
            fontFeatures: kTabularFigures,
          );
    return Text(
      daysUntilLabel(expiry, from: from),
      style: style,
      textAlign: TextAlign.end,
    );
  }
}

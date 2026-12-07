import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/enums.dart';
import '../../core/fx.dart';
import '../../core/money.dart';
import '../../theme/app_theme.dart';
import 'remaining_time.dart';

class ResourceTile extends StatelessWidget {
  const ResourceTile({
    super.key,
    required this.title,
    this.subtitle,
    this.expiry,
    this.fee,
    this.currency,
    this.display,
    this.fx,
    this.onTap,
    this.trailing,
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
  final Widget? trailing;
  final bool showExpiry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    String? feeLine;
    if (fee != null && currency != null) {
      if (display != null && fx != null) {
        final converted = fx!.convert(fee!, currency!, display!);
        feeLine = formatMoney(converted, display!, withCode: true);
      } else {
        feeLine = formatMoney(fee!, currency!);
      }
    }
    final sub = [
      if (subtitle != null && subtitle!.trim().isNotEmpty) ?subtitle?.trim(),
      ?feeLine,
    ].join('  ');

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    if (sub.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.muted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing ??
                  (showExpiry
                      ? RemainingTime(expiry: expiry)
                      : Icon(Icons.chevron_right, color: colors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = AppStyle.of(context);
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        fillColor: style.sticker ? colors.surfaceRaised : colors.tint,
        prefixIcon: const Icon(Icons.search),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(style.radiusMd),
          borderSide: style.sticker
              ? BorderSide(color: colors.divider, width: style.borderWidth)
              : BorderSide.none,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(style.radiusMd),
          borderSide: style.sticker
              ? BorderSide(color: colors.divider, width: style.borderWidth)
              : BorderSide.none,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              ),
      ),
    );
  }
}

String isoOrDash(DateTime? d) => d == null ? '—' : formatIso(d);

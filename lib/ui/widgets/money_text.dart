import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../core/money.dart';
import '../../theme/app_theme.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount,
    this.currency, {
    super.key,
    this.style,
    this.withCode = true,
  });

  final num amount;
  final MoneyCurrency currency;
  final TextStyle? style;
  final bool withCode;

  @override
  Widget build(BuildContext context) {
    return Text(
      formatMoney(amount, currency, withCode: withCode),
      style: (style ?? const TextStyle()).copyWith(fontFeatures: kTabularFigures),
    );
  }
}

class CurrencyBreakdown extends StatelessWidget {
  const CurrencyBreakdown({
    super.key,
    required this.amounts,
    this.prefix = '',
    this.style,
    this.emptyLabel = '—',
  });

  final Map<MoneyCurrency, double> amounts;
  final String prefix;
  final TextStyle? style;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final keys = sortCurrencies(amounts.keys.where((k) => (amounts[k] ?? 0) != 0));
    if (keys.isEmpty) {
      return Text(emptyLabel, style: style);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in keys)
          Text(
            '$prefix${formatMoney(amounts[c]!, c)}',
            style: style,
          ),
      ],
    );
  }
}

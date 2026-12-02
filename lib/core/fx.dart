/// Display-currency conversion using CNY-quoted rates.
///
/// Default rates are the official CFETS (中国外汇交易中心) RMB central
/// parity (人民币汇率中间价) for 2026-12-01, not a made-up mid-market guess.
/// Amounts in the original currency are never added together until converted.
library;

import 'enums.dart';
import 'money.dart';

/// How many CNY equal 1 unit of each currency.
class FxTable {
  const FxTable({
    required this.cnyPerUnit,
    required this.source,
    required this.sourceDate,
    this.userEdited = false,
  });

  /// CNY per 1 unit of the map key. [MoneyCurrency.cny] must be 1.
  final Map<MoneyCurrency, double> cnyPerUnit;
  final String source;
  final String sourceDate; // yyyy-MM-dd
  final bool userEdited;

  static const officialSource = '中国外汇交易中心（CFETS）人民币汇率中间价';
  static const officialSourceDate = '2026-12-01';

  /// 1 USD = 6.7069 CNY; 1 CAD = 4.6788 CNY; 100 JPY = 4.1921 CNY.
  /// Published 2026-12-01 by CFETS (PBOC authorization), corroborated by
  /// 中新网 (USD), 同花顺财经 / 金投外汇, SAFE 中间价表, and Bank of China
  /// "Middle Rate" the same morning.
  static const officialCnyPerUnit = <MoneyCurrency, double>{
    MoneyCurrency.cny: 1.0,
    MoneyCurrency.usd: 6.7069,
    MoneyCurrency.cad: 4.6788,
    MoneyCurrency.jpy: 0.041921,
  };

  static const official = FxTable(
    cnyPerUnit: officialCnyPerUnit,
    source: officialSource,
    sourceDate: officialSourceDate,
    userEdited: false,
  );

  double cnyPer(MoneyCurrency currency) {
    return cnyPerUnit[currency] ?? officialCnyPerUnit[currency] ?? 1;
  }

  /// Converts [amount] from [from] into [to] using the CNY cross.
  double convert(num amount, MoneyCurrency from, MoneyCurrency to) {
    if (from == to) return amount.toDouble();
    final fromCny = cnyPer(from);
    final toCny = cnyPer(to);
    if (fromCny <= 0 || toCny <= 0) {
      throw ArgumentError('汇率必须为正数');
    }
    return amount.toDouble() * fromCny / toCny;
  }

  /// Sums a per-currency map after converting each entry into [to].
  /// Never adds mixed currencies before conversion.
  double convertMap(Map<MoneyCurrency, double> amounts, MoneyCurrency to) {
    var total = 0.0;
    for (final entry in amounts.entries) {
      total += convert(entry.value, entry.key, to);
    }
    return total;
  }

  FxTable copyWith({
    Map<MoneyCurrency, double>? cnyPerUnit,
    String? source,
    String? sourceDate,
    bool? userEdited,
  }) {
    return FxTable(
      cnyPerUnit: cnyPerUnit ?? this.cnyPerUnit,
      source: source ?? this.source,
      sourceDate: sourceDate ?? this.sourceDate,
      userEdited: userEdited ?? this.userEdited,
    );
  }

  /// Human-readable quotes, always expressed against CNY (the official quote).
  String quotesLabel() {
    final usd = formatFxRate(cnyPer(MoneyCurrency.usd));
    final cad = formatFxRate(cnyPer(MoneyCurrency.cad));
    final jpy100 = formatFxRate(cnyPer(MoneyCurrency.jpy) * 100);
    return '1 美元 = $usd 人民币，1 加元 = $cad 人民币，100 日元 = $jpy100 人民币';
  }

  String attribution() {
    if (userEdited) {
      return '当前为自定义汇率。默认中间价来源：$officialSource（$officialSourceDate）。';
    }
    return '汇率来源：$source（$sourceDate）。';
  }
}

class ConvertedTotals {
  const ConvertedTotals({required this.income, required this.expense});

  final double income;
  final double expense;

  /// Profit when positive, loss when negative.
  double get profit => income - expense;
}

ConvertedTotals convertLedgerTotals({
  required Map<MoneyCurrency, double> income,
  required Map<MoneyCurrency, double> expense,
  required MoneyCurrency display,
  required FxTable fx,
}) {
  return ConvertedTotals(
    income: fx.convertMap(income, display),
    expense: fx.convertMap(expense, display),
  );
}

String formatFxRate(num value, {int maxDecimals = 6}) {
  var text = value.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  return text;
}

String formatConverted(
  num amount,
  MoneyCurrency display, {
  MoneyCurrency? original,
  num? originalAmount,
}) {
  final primary = formatMoney(amount, display);
  if (original == null || original == display || originalAmount == null) {
    return primary;
  }
  return '$primary（${formatMoney(originalAmount, original)}）';
}

import 'package:intl/intl.dart';

import 'enums.dart';

String formatMoney(num amount, MoneyCurrency currency, {bool withCode = true}) {
  final decimals = currency.decimals;
  final pattern = decimals == 0 ? '#,##0' : '#,##0.${'0' * decimals}';
  final number = NumberFormat(pattern).format(amount);
  if (withCode) {
    return '${currency.symbol} $number';
  }
  return number;
}

/// Parses a user-typed amount, accepting commas and full-width digits.
double? parseMoney(String? raw) {
  if (raw == null) return null;
  var s = raw.trim();
  if (s.isEmpty) return null;
  const full = '０１２３４５６７８９．，';
  const half = '0123456789.,';
  final buf = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final i = full.indexOf(ch);
    buf.write(i >= 0 ? half[i] : ch);
  }
  s = buf.toString().replaceAll(',', '').replaceAll(' ', '');
  return double.tryParse(s);
}

Map<MoneyCurrency, double> addAmount(
  Map<MoneyCurrency, double> into,
  MoneyCurrency currency,
  double amount,
) {
  into[currency] = (into[currency] ?? 0) + amount;
  return into;
}

/// Stable display order: USD, JPY, CNY, CAD, then any extras.
List<MoneyCurrency> sortCurrencies(Iterable<MoneyCurrency> currencies) {
  final list = currencies.toSet().toList();
  int rank(MoneyCurrency c) => switch (c) {
    MoneyCurrency.usd => 0,
    MoneyCurrency.jpy => 1,
    MoneyCurrency.cny => 2,
    MoneyCurrency.cad => 3,
  };
  list.sort((a, b) => rank(a).compareTo(rank(b)));
  return list;
}

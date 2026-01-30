import 'package:intl/intl.dart';

NumberFormat currencyFormatter() {
  return NumberFormat.currency(
    locale: 'en_NP',
    decimalDigits: 2,
    symbol: 'रू',
    name: 'NPR',
  );
}

extension CurrencyFormatterExtension on num {
  String formatNpr() {
    final formatter = currencyFormatter();
    return formatter.format(this);
  }
}

import 'package:intl/intl.dart';

final _cop = NumberFormat.currency(
  locale: 'es_CO',
  symbol: r'$',
  decimalDigits: 0,
);

/// Formatea pesos colombianos enteros, por ejemplo 11900 -> "$ 11.900".
String formatCop(int value) => _cop.format(value);

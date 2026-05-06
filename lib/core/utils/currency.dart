import 'package:intl/intl.dart';

class Currency {
  static final _formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  static String format(num value) => _formatter.format(value);
}

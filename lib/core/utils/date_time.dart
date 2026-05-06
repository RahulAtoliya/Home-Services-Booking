import 'package:intl/intl.dart';

class DateTimeText {
  static String date(DateTime value) => DateFormat('dd MMM yyyy').format(value);
  static String month(DateTime value) => DateFormat('MMM yyyy').format(value);
}

import 'package:intl/intl.dart';

class Fmt {
  static final _money = NumberFormat('#,##0', 'fr_FR');
  static String money(double v, {String currency = 'FCFA'}) =>
      '${_money.format(v)} $currency';

  static String date(DateTime d) =>
      DateFormat('dd/MM/yyyy', 'fr_FR').format(d);

  static String time(DateTime d) =>
      DateFormat('HH:mm', 'fr_FR').format(d);

  static String dateTime(DateTime d) =>
      DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(d);
}

import 'package:intl/intl.dart';

/// Number and date formats from UISpec.md §1 and §7.
/// Latin digits in both languages, so formats are always built with 'en'.
abstract final class Fmt {
  static final _money = NumberFormat('#,##0.00', 'en');
  static final _int = NumberFormat('#,##0', 'en');
  static final _day = DateFormat('EEE d MMM', 'en_US');
  static final _time = DateFormat('HH:mm', 'en_US');

  /// `৳ 1,234.00`
  static String money(num v) => '৳ ${_money.format(v)}';

  /// Whole pairs, e.g. `1,204`.
  static String pairs(num v) => _int.format(v);

  /// `250k`, `1.2M` for chart axis ticks (UISpec.md §6).
  static String short(num v) {
    if (v.abs() >= 1000000) {
      final m = v / 1000000;
      return '${m.toStringAsFixed(m >= 10 ? 0 : 1).replaceAll('.0', '')}M';
    }
    if (v.abs() >= 1000) return '${(v / 1000).round()}k';
    return _int.format(v);
  }

  /// `1,234.00` with no currency sign, for receipt columns.
  static String plain(num v) => _money.format(v);

  /// `07/12/26` for the receipt header.
  static String shortDate(DateTime d) => DateFormat('dd/MM/yy', 'en_US').format(d);

  /// `Mon`
  static String weekday(DateTime d) => DateFormat('EEE', 'en_US').format(d);

  /// `Dec`
  static String month(DateTime d) => DateFormat('MMM', 'en_US').format(d);

  /// `Mon 7 Dec`
  static String day(DateTime d) => _day.format(d);

  /// `09 Dec 2026`
  static String date(DateTime d) => DateFormat('dd MMM yyyy', 'en_US').format(d);

  /// `09 Dec` for list rows.
  static String dayMonth(DateTime d) => DateFormat('dd MMM', 'en_US').format(d);

  /// 24 h `14:05`
  static String time(DateTime d) => _time.format(d);
}

/// VAT maths (PRD.md §4): counter prices include 7.5% VAT.
abstract final class Vat {
  static const retailRate = 0.075;

  /// VAT contained in a VAT-inclusive amount, rounded to 2 decimals.
  static double includedIn(double gross, {double rate = retailRate}) =>
      _r2(gross - gross / (1 + rate));

  /// VAT added on top of a VAT-exclusive amount (purchase lines).
  static double addedTo(double net, double rate) => _r2(net * rate);

  static double _r2(double v) => (v * 100).roundToDouble() / 100;
}

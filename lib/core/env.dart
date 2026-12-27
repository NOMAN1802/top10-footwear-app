/// Build-time switches. See TRD.md §3.
///
/// `flutter run --dart-define=DATA_SOURCE=mock` (default) or `=odoo`.
enum DataSource { mock, odoo }

class Env {
  Env._();

  static const String _dataSource =
      String.fromEnvironment('DATA_SOURCE', defaultValue: 'mock');

  static DataSource get dataSource =>
      _dataSource == 'odoo' ? DataSource.odoo : DataSource.mock;

  /// Odoo server set at build time. Values saved in 14 Server settings
  /// (Schema.md §3) take over from these.
  static const String odooUrl = String.fromEnvironment('ODOO_URL');
  static const String odooDb = String.fromEnvironment('ODOO_DB');

  /// Minutes after the shift start a check-in still counts as on time
  /// (PRD.md §7: 10 until the client confirms).
  static const int lateGraceMinutes = int.fromEnvironment('LATE_GRACE_MIN', defaultValue: 10);

  /// PIN that opens Server settings (`--dart-define=ADMIN_PIN=…`). The demo
  /// build uses 0000; an Odoo build without one keeps the screen locked.
  static const String _adminPin = String.fromEnvironment('ADMIN_PIN');
  static String get adminPin =>
      _adminPin.isNotEmpty ? _adminPin : (dataSource == DataSource.mock ? '0000' : '');
}

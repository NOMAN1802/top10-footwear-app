import 'package:material_ui/material_ui.dart';

import '../data/local/settings_store.dart';
import '../data/odoo/odoo_client.dart';
import '../data/repositories.dart';

/// 14 Server settings (AppFlow J8, Schema.md §3).
class ServerSettingsViewModel extends ChangeNotifier {
  ServerSettingsViewModel(this.repos, {Future<String> Function(String url, String db)? probe})
      : _probe = probe ?? _odooVersion;
  final Repositories repos;
  final Future<String> Function(String url, String db) _probe;

  static Future<String> _odooVersion(String url, String db) =>
      OdooClient(baseUrl: url, db: db).serverVersion();

  String url = '';
  String db = '';
  bool loaded = false;
  bool busy = false;

  /// Result of the last test or save: ok, not_https, no_db, unreachable.
  String? result;
  String? version;

  Future<void> load() async {
    final s = await repos.serverSettings();
    url = s.url;
    db = s.db;
    loaded = true;
    notifyListeners();
  }

  /// Error code for the form, or null when it can be used.
  static String? check(String url, String db) {
    try {
      if (OdooClient.checkServerUrl(url).isEmpty) return 'not_https';
    } on ArgumentError {
      return 'not_https';
    }
    return db.trim().isEmpty ? 'no_db' : null;
  }

  Future<void> test(String url, String db) async {
    result = check(url, db);
    version = null;
    if (result != null) return notifyListeners();
    busy = true;
    notifyListeners();
    try {
      version = await _probe(OdooClient.checkServerUrl(url), db.trim());
      result = 'ok';
    } catch (_) {
      result = 'unreachable';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Saves and returns true, or sets [result] to the problem.
  Future<bool> save(String url, String db) async {
    result = check(url, db);
    if (result != null) {
      notifyListeners();
      return false;
    }
    await repos.saveServerSettings(ServerSettings(url: url, db: db));
    this.url = OdooClient.checkServerUrl(url);
    this.db = db.trim();
    return true;
  }
}

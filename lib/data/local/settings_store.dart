import 'local_db.dart';

/// Small key → value settings kept on the phone (Schema.md "Local cache"
/// → `settings`). Drift on phones, memory on web.
abstract interface class SettingsStore {
  Future<String?> get(String key);
  Future<void> set(String key, String value);
}

class MemorySettingsStore implements SettingsStore {
  final _m = <String, String>{};
  @override
  Future<String?> get(String key) async => _m[key];
  @override
  Future<void> set(String key, String value) async => _m[key] = value;
}

class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this.db);
  final LocalDb db;
  @override
  Future<String?> get(String key) => db.setting(key);
  @override
  Future<void> set(String key, String value) => db.setSetting(key, value);
}

/// Server address and database chosen in 14 Server settings.
class ServerSettings {
  const ServerSettings({required this.url, required this.db});
  final String url;
  final String db;

  static const urlKey = 'server_url';
  static const dbKey = 'server_db';

  /// Saved values, else the build-time ones.
  static Future<ServerSettings> load(SettingsStore s,
          {required String fallbackUrl, required String fallbackDb}) async =>
      ServerSettings(
        url: await s.get(urlKey) ?? fallbackUrl,
        db: await s.get(dbKey) ?? fallbackDb,
      );

  Future<void> save(SettingsStore s) async {
    await s.set(urlKey, url);
    await s.set(dbKey, db);
  }
}

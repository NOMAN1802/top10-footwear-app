import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the Odoo `session_id` is kept between app starts (Schema.md §3:
/// session in secure storage, never the plain password).
abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String sessionId);
  Future<void> clear();
}

class MemorySessionStore implements SessionStore {
  String? _v;
  @override
  Future<String?> read() async => _v;
  @override
  Future<void> write(String sessionId) async => _v = sessionId;
  @override
  Future<void> clear() async => _v = null;
}

/// Android Keystore / iOS Keychain via `flutter_secure_storage`.
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
      : _s = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;
  static const _key = 'odoo_session_id';

  @override
  Future<String?> read() => _s.read(key: _key);
  @override
  Future<void> write(String sessionId) => _s.write(key: _key, value: sessionId);
  @override
  Future<void> clear() => _s.delete(key: _key);
}

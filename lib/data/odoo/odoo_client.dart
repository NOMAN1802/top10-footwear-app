import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'session_store.dart';

/// Raised when Odoo returns a JSON-RPC error.
class OdooException implements Exception {
  OdooException(this.message, {this.name});
  final String message;

  /// e.g. `odoo.http.SessionExpiredException`.
  final String? name;
  bool get sessionExpired =>
      name?.contains('SessionExpired') == true || message.contains('Session Expired');
  bool get accessDenied =>
      name?.contains('AccessDenied') == true || name?.contains('AccessError') == true;
  @override
  String toString() => 'OdooException($name: $message)';
}

/// The server could not be reached (no network, timeout, TLS failure).
class OdooNetworkException implements Exception {
  OdooNetworkException(this.cause);
  final Object cause;
  @override
  String toString() => 'OdooNetworkException($cause)';
}

/// The only class that speaks Odoo's JSON-RPC (TRD.md §1, §3).
/// If the client ships a REST gateway instead, only this class changes.
///
/// The `session_id` cookie is read from `Set-Cookie` and sent back by hand,
/// then kept in a [SessionStore] (secure storage on phones). On the web the
/// browser owns cookies, so the request just carries credentials.
class OdooClient {
  OdooClient({
    required String baseUrl,
    required this.db,
    Dio? dio,
    SessionStore? store,
  })  : _store = store ?? MemorySessionStore(),
        _url = checkServerUrl(baseUrl),
        _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              contentType: Headers.jsonContentType,
            ));

  final Dio _dio;
  final SessionStore _store;
  String db;
  String _url;
  String get baseUrl => _url;

  /// TRD.md §5: HTTPS only. Returns the URL without a trailing slash, or
  /// throws [ArgumentError]. An empty URL is allowed until it is set in
  /// Server settings.
  static String checkServerUrl(String url) {
    final u = url.trim().replaceFirst(RegExp(r'/+$'), '');
    if (u.isEmpty) return u;
    final p = Uri.tryParse(u);
    if (p == null || p.scheme != 'https' || p.host.isEmpty) {
      throw ArgumentError.value(url, 'url', 'must be an https:// address');
    }
    return u;
  }

  /// Points the client at another server (Server settings). Drops the
  /// current session, which belongs to the old server.
  Future<void> configure({required String baseUrl, required String db}) async {
    _url = checkServerUrl(baseUrl);
    _dio.options.baseUrl = _url;
    this.db = db.trim();
    _sessionId = null;
    await _store.clear();
  }

  /// `/web/webclient/version_info` (no sign-in needed): checks the address
  /// reaches an Odoo server and returns its version, e.g. "13.0+e".
  Future<String> serverVersion() async {
    final r = await _rpc('/web/webclient/version_info', {});
    return (r as Map)['server_version'].toString();
  }
  String? _sessionId;
  int _rpcId = 0;

  /// Called once when Odoo says the session expired (or HTTP 401), so the
  /// app can go back to Sign in. Pending orders stay queued.
  void Function()? onSessionExpired;

  Future<dynamic> _rpc(String path, Map<String, dynamic> params) async {
    final Response<Map<String, dynamic>> res;
    try {
      res = await _dio.post<Map<String, dynamic>>(
        path,
        data: {'jsonrpc': '2.0', 'method': 'call', 'params': params, 'id': ++_rpcId},
        options: Options(
          headers: {if (!kIsWeb && _sessionId != null) 'Cookie': 'session_id=$_sessionId'},
          extra: {if (kIsWeb) 'withCredentials': true},
        ),
      );
    } on DioException catch (e) {
      // A bad certificate is never treated as "offline" (TRD.md §5).
      if (e.type == DioExceptionType.badCertificate) {
        throw OdooException('Server certificate is not valid', name: 'certificate');
      }
      if (e.response?.statusCode == 401) {
        await _expired();
        throw OdooException('Session Expired', name: 'odoo.http.SessionExpiredException');
      }
      throw OdooNetworkException(e);
    }
    for (final c in res.headers.map['set-cookie'] ?? const <String>[]) {
      final m = RegExp(r'session_id=([^;]+)').firstMatch(c);
      if (m != null && m.group(1) != _sessionId) {
        _sessionId = m.group(1);
        await _store.write(_sessionId!);
      }
    }
    final body = res.data ?? const {};
    final err = body['error'];
    if (err is Map) {
      final data = err['data'];
      final e = OdooException(
        (data is Map ? data['message'] : null)?.toString() ?? err['message'].toString(),
        name: data is Map ? data['name']?.toString() : null,
      );
      if (e.sessionExpired) await _expired();
      throw e;
    }
    return body['result'];
  }

  Future<void> _expired() async {
    _sessionId = null;
    await _store.clear();
    onSessionExpired?.call();
  }

  /// Loads a session kept from an earlier app start. True if one was found.
  Future<bool> restoreSession() async {
    _sessionId = await _store.read();
    return _sessionId != null;
  }

  /// `POST /web/session/authenticate` → session info (`uid`, `user_context`).
  /// A wrong password comes back as `uid: false`.
  Future<Map<String, dynamic>> authenticate(String login, String password) async =>
      Map<String, dynamic>.from(await _rpc('/web/session/authenticate',
          {'db': db, 'login': login, 'password': password}) as Map);

  /// `/web/session/destroy`; the local session is dropped even offline.
  Future<void> logout() async {
    try {
      await _rpc('/web/session/destroy', {});
    } catch (_) {}
    _sessionId = null;
    await _store.clear();
  }

  /// `/web/dataset/call_kw` for any model method.
  Future<dynamic> call(String model, String method,
          [List<dynamic> args = const [], Map<String, dynamic> kwargs = const {}]) =>
      _rpc('/web/dataset/call_kw/$model/$method',
          {'model': model, 'method': method, 'args': args, 'kwargs': kwargs});

  Future<List<Map<String, dynamic>>> searchRead(
    String model, {
    List<dynamic> domain = const [],
    List<String> fields = const [],
    int? limit,
    int? offset,
    String? order,
    Map<String, dynamic>? context,
  }) async {
    final r = await call(model, 'search_read', [], {
      'domain': domain,
      'fields': fields,
      'limit': ?limit,
      'offset': ?offset,
      'order': ?order,
      'context': ?context,
    });
    return _rows(r);
  }

  Future<List<Map<String, dynamic>>> read(String model, List<int> ids,
      {List<String> fields = const [], Map<String, dynamic>? context}) async {
    if (ids.isEmpty) return const [];
    final r = await call(model, 'read', [ids], {'fields': fields, 'context': ?context});
    return _rows(r);
  }

  Future<int> create(String model, Map<String, dynamic> values) async =>
      await call(model, 'create', [values]) as int;

  Future<void> write(String model, List<int> ids, Map<String, dynamic> values) =>
      call(model, 'write', [ids, values]);

  Future<List<Map<String, dynamic>>> readGroup(
    String model, {
    required List<dynamic> domain,
    required List<String> fields,
    required List<String> groupBy,
    bool lazy = false,
    String? orderBy,
    Map<String, dynamic>? context,
  }) async {
    final r = await call(model, 'read_group', [], {
      'domain': domain,
      'fields': fields,
      'groupby': groupBy,
      'lazy': lazy,
      'orderby': ?orderBy,
      'context': ?context,
    });
    return _rows(r);
  }

  static List<Map<String, dynamic>> _rows(Object? r) =>
      [for (final x in r as List) Map<String, dynamic>.from(x as Map)];

  bool get hasSession => _sessionId != null;
}

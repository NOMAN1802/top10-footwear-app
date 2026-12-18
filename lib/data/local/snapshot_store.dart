import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../odoo/odoo_client.dart';
import 'local_db.dart';

/// No connection to the server (mock: the demo offline switch).
class OfflineException implements Exception {
  const OfflineException();
}

/// True when [e] means "the server could not be reached", so a screen may
/// show its last saved copy instead (TRD.md §5 Offline).
bool isOffline(Object e) => e is OfflineException || e is OdooNetworkException;

/// A JSON copy of an answer and when it was saved.
class Snapshot {
  const Snapshot(this.body, this.savedAt);
  final Object? body;
  final DateTime savedAt;
}

/// Last known answers kept on the phone (Schema.md "Local cache" →
/// `snapshots`). Drift on phones, memory on web.
abstract interface class SnapshotStore {
  Future<Snapshot?> read(String key);
  Future<void> write(String key, Object? body);
  Future<void> clear();
}

class MemorySnapshotStore implements SnapshotStore {
  MemorySnapshotStore({DateTime Function()? clock}) : _now = clock ?? DateTime.now;
  final DateTime Function() _now;
  final _rows = <String, (String, DateTime)>{};

  @override
  Future<Snapshot?> read(String key) async {
    final r = _rows[key];
    return r == null ? null : Snapshot(jsonDecode(r.$1), r.$2);
  }

  @override
  Future<void> write(String key, Object? body) async => _rows[key] = (jsonEncode(body), _now());

  @override
  Future<void> clear() async => _rows.clear();
}

class DriftSnapshotStore implements SnapshotStore {
  DriftSnapshotStore(this.db);
  final LocalDb db;

  @override
  Future<Snapshot?> read(String key) async {
    final r = await db.customSelect('SELECT body, saved_at FROM snapshots WHERE key = ?',
        variables: [Variable.withString(key)]).getSingleOrNull();
    if (r == null) return null;
    return Snapshot(jsonDecode(r.read<String>('body')),
        DateTime.fromMillisecondsSinceEpoch(r.read<int>('saved_at')));
  }

  @override
  Future<void> write(String key, Object? body) => db.customStatement(
      'INSERT OR REPLACE INTO snapshots (key, body, saved_at) VALUES (?, ?, ?)',
      [key, jsonEncode(body), DateTime.now().millisecondsSinceEpoch]);

  @override
  Future<void> clear() => db.customStatement('DELETE FROM snapshots');
}

/// Collects, for one screen load, the oldest saved copy that was used in
/// place of a live answer. Set as a zone value by `LoadViewModel.load`.
class StaleCollector {
  DateTime? oldest;
  void add(DateTime t) {
    if (oldest == null || t.isBefore(oldest!)) oldest = t;
  }

  static const zoneKey = #top10StaleCollector;
  static StaleCollector? get current => Zone.current[zoneKey] as StaleCollector?;

  /// Runs [body] and returns its result with the oldest saved copy it used.
  static Future<(T, DateTime?)> run<T>(Future<T> Function() body) async {
    final c = StaleCollector();
    final v = await runZoned(body, zoneValues: {zoneKey: c});
    return (v, c.oldest);
  }
}

/// Runs [live]; saves its answer under [key]. When offline, answers from the
/// saved copy instead and tells the current [StaleCollector] how old it is.
Future<T> withSnapshot<T>(
  SnapshotStore store,
  String key,
  Future<T> Function() live, {
  required Object? Function(T) encode,
  required T Function(Object?) decode,
}) async {
  try {
    final v = await live();
    await store.write(key, encode(v));
    return v;
  } catch (e) {
    if (!isOffline(e)) rethrow;
    final s = await store.read(key);
    if (s == null) rethrow;
    StaleCollector.current?.add(s.savedAt);
    return decode(s.body);
  }
}

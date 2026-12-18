import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../models/pos.dart';
import 'offline_queue.dart';

/// On-phone SQLite (drift) for the offline POS queue and settings
/// (Schema.md "Local cache"). Plain SQL, so no code generation is needed;
/// the catalogue cache tables are added with the Odoo connection.
class LocalDb extends GeneratedDatabase {
  LocalDb([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'top10_footwear'));

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  int get schemaVersion => 2;

  static const _snapshots = 'CREATE TABLE IF NOT EXISTS snapshots (key TEXT PRIMARY KEY, '
      'body TEXT NOT NULL, saved_at INTEGER NOT NULL)';

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await customStatement(
              'CREATE TABLE pending_orders (uid TEXT PRIMARY KEY, body TEXT NOT NULL, '
              'created_at INTEGER NOT NULL)');
          await customStatement(
              'CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
          await customStatement(_snapshots);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await customStatement(_snapshots);
        },
      );

  Future<String?> setting(String key) async {
    final r = await customSelect('SELECT value FROM settings WHERE key = ?',
        variables: [Variable.withString(key)]).getSingleOrNull();
    return r?.read<String>('value');
  }

  Future<void> setSetting(String key, String value) => customStatement(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)', [key, value]);
}

class DriftPendingOrderStore implements PendingOrderStore {
  DriftPendingOrderStore(this.db);
  final LocalDb db;

  @override
  Future<List<PosOrder>> all() async {
    final rows = await db
        .customSelect('SELECT body FROM pending_orders ORDER BY created_at')
        .get();
    return [
      for (final r in rows)
        PosOrder.fromJson(jsonDecode(r.read<String>('body')) as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> add(PosOrder order) => db.customStatement(
        'INSERT OR REPLACE INTO pending_orders (uid, body, created_at) VALUES (?, ?, ?)',
        [order.uid, jsonEncode(order.toJson()), DateTime.now().millisecondsSinceEpoch],
      );

  @override
  Future<void> remove(String uid) =>
      db.customStatement('DELETE FROM pending_orders WHERE uid = ?', [uid]);
}

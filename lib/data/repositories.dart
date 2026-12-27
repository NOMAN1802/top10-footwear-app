import 'package:flutter/foundation.dart' show kIsWeb;

import '../core/env.dart';
import 'cached/cached_repositories.dart';
import 'local/local_db.dart';
import 'local/settings_store.dart';
import 'local/snapshot_store.dart';
import 'local/offline_queue.dart';
import 'mock/mock_db.dart';
import 'mock/mock_repositories.dart';
import 'mock/mock_staff.dart';
import 'odoo/odoo_client.dart';
import 'odoo/odoo_context.dart';
import 'odoo/session_store.dart';
import 'odoo/odoo_repositories.dart';
import 'repositories/access_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/pos_repository.dart';
import 'repositories/purchase_repository.dart';
import 'repositories/report_repository.dart';
import 'repositories/staff_repository.dart';
import 'repositories/stock_repository.dart';

/// The single switch between mock and Odoo data (TRD.md §3).
/// Screens and view-models only ever see these interfaces.
class Repositories {
  Repositories({
    required this.auth,
    required this.catalog,
    required this.stock,
    required this.queue,
    required this.purchase,
    required this.report,
    required this.staff,
    required this.access,
    this.mockDb,
    this.odoo,
    required this.snapshots,
    SettingsStore? settings,
  }) : settings = settings ?? MemorySettingsStore();

  /// Server settings and other small values kept on the phone.
  final SettingsStore settings;

  /// Server address in use: saved in Server settings, else build-time.
  Future<ServerSettings> serverSettings() => ServerSettings.load(settings,
      fallbackUrl: Env.odooUrl, fallbackDb: Env.odooDb);

  /// Saves the server and, for the Odoo build, points the client at it.
  Future<void> saveServerSettings(ServerSettings s) async {
    final url = OdooClient.checkServerUrl(s.url); // throws when not https
    await ServerSettings(url: url, db: s.db.trim()).save(settings);
    await odoo?.client.configure(baseUrl: url, db: s.db);
  }

  /// Applies saved Server settings at app start.
  Future<void> applySavedServer() async {
    final c = odoo?.client;
    if (c == null) return;
    final s = await serverSettings();
    if (s.url != c.baseUrl || s.db != c.db) {
      try {
        await c.configure(baseUrl: s.url, db: s.db);
      } on ArgumentError {
        // A bad saved address: keep the build-time one.
      }
    }
  }

  /// Last known answers for offline use (TRD.md §5).
  final SnapshotStore snapshots;

  /// Set only for `DATA_SOURCE=odoo`: the client and shared caches.
  final OdooContext? odoo;

  final AuthRepository auth;
  final CatalogRepository catalog;
  final StockRepository stock;
  /// All POS calls go through the offline queue (TRD.md §5).
  final PosRepositoryWithQueue queue;
  PosRepository get pos => queue;

  /// Set only for `DATA_SOURCE=mock`, for demo switches such as offline.
  final MockDb? mockDb;
  final PurchaseRepository purchase;
  final ReportRepository report;

  /// The demo clock in the mock build, the phone's clock otherwise.
  DateTime now() => mockDb?.now() ?? DateTime.now();

  /// Employees and attendance; needs a connection.
  final StaffRepository staff;
  final AccessRepository access;

  factory Repositories.mock(
      [MockDb? db, PendingOrderStore? store, SnapshotStore? snapshots, SettingsStore? settings]) {
    final d = db ?? MockDb();
    final snaps = snapshots ?? MemorySnapshotStore();
    return Repositories(
      snapshots: snaps,
      settings: settings,
      mockDb: d,
      auth: MockAuthRepository(d),
      catalog: MockCatalogRepository(d),
      stock: CachedStockRepository(MockStockRepository(d), snaps),
      queue: PosRepositoryWithQueue(MockPosRepository(d), store ?? MemoryPendingOrderStore()),
      purchase: MockPurchaseRepository(d),
      report: CachedReportRepository(MockReportRepository(d), snaps),
      staff: MockStaffRepository(d),
      access: MockAccessRepository(d),
    );
  }

  factory Repositories.odoo(OdooClient c, PendingOrderStore store,
      [SnapshotStore? snapshots, SettingsStore? settings]) {
    final ctx = OdooContext(c);
    final snaps = snapshots ?? MemorySnapshotStore();
    final catalog = OdooCatalogRepository(ctx, snapshots: snaps);
    return Repositories(
      odoo: ctx,
      snapshots: snaps,
      settings: settings,
      auth: OdooAuthRepository(ctx),
      catalog: catalog,
      stock: CachedStockRepository(OdooStockRepository(ctx, catalog), snaps),
      queue: PosRepositoryWithQueue(OdooPosRepository(ctx), store),
      purchase: OdooPurchaseRepository(ctx),
      report: CachedReportRepository(OdooReportRepository(ctx, catalog), snaps),
      staff: OdooStaffRepository(ctx),
      access: OdooAccessRepository(ctx),
    );
  }

  /// Phones keep the offline queue in SQLite (drift); web keeps it in memory.
  factory Repositories.fromEnv() {
    final db = kIsWeb ? null : LocalDb();
    final PendingOrderStore store =
        db == null ? MemoryPendingOrderStore() : DriftPendingOrderStore(db);
    final SnapshotStore snaps = db == null ? MemorySnapshotStore() : DriftSnapshotStore(db);
    final SettingsStore settings = db == null ? MemorySettingsStore() : DriftSettingsStore(db);
    return switch (Env.dataSource) {
      DataSource.mock => Repositories.mock(null, store, snaps, settings),
      DataSource.odoo =>
        Repositories.odoo(
          OdooClient(
              baseUrl: Env.odooUrl,
              db: Env.odooDb,
              store: kIsWeb ? MemorySessionStore() : SecureSessionStore()),
          store,
          snaps,
          settings),
    };
  }
}

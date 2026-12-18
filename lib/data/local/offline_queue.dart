import 'dart:convert';

import 'package:material_ui/material_ui.dart' show ChangeNotifier;

import '../../models/pos.dart';
import '../repositories/pos_repository.dart';

/// Where queued orders are kept between app starts (Schema.md "Local cache"
/// → `pending_orders`). [DriftPendingOrderStore] on phones, memory on web.
abstract interface class PendingOrderStore {
  Future<List<PosOrder>> all();
  Future<void> add(PosOrder order);
  Future<void> remove(String uid);
}

class MemoryPendingOrderStore implements PendingOrderStore {
  final _rows = <String, String>{};

  @override
  Future<List<PosOrder>> all() async => [
        for (final j in _rows.values)
          PosOrder.fromJson(jsonDecode(j) as Map<String, dynamic>),
      ];

  @override
  Future<void> add(PosOrder order) async =>
      _rows[order.uid] = jsonEncode(order.toJson());

  @override
  Future<void> remove(String uid) async => _rows.remove(uid);
}

/// Wraps any [PosRepository] so a sale is never lost when the connection
/// drops (TRD.md §5 Offline): the order is kept locally and replayed with
/// the same uid, which Odoo de-duplicates.
class PosRepositoryWithQueue extends ChangeNotifier implements PosRepository {
  PosRepositoryWithQueue(this._inner, this._store);
  final PosRepository _inner;
  final PendingOrderStore _store;

  int _pending = 0;
  int get pendingCount => _pending;

  Future<void> refreshCount() async {
    _pending = (await _store.all()).length;
    notifyListeners();
  }

  @override
  Future<PosOrder> submitOrder(PosOrder order) async {
    try {
      return await _inner.submitOrder(order);
    } on PosSubmitException catch (e) {
      if (e.code == 'duplicate') return order.copyWith(synced: true);
      await _store.add(order);
      await refreshCount();
      return order.copyWith(synced: false);
    } catch (_) {
      // Network errors from Dio etc. are treated as offline.
      await _store.add(order);
      await refreshCount();
      return order.copyWith(synced: false);
    }
  }

  /// Replays queued orders, oldest first; returns how many were accepted.
  Future<int> flush() async {
    var sent = 0;
    final queued = await _store.all()
      ..sort((a, b) => a.dateOrder.compareTo(b.dateOrder));
    for (final o in queued) {
      try {
        await _inner.submitOrder(o);
        await _store.remove(o.uid);
        sent++;
      } on PosSubmitException catch (e) {
        if (e.code != 'duplicate') break; // still offline: try again later
        await _store.remove(o.uid);
        sent++;
      } catch (_) {
        break;
      }
    }
    await refreshCount();
    return sent;
  }

  /// Queued orders show in the day's list, tagged "waiting to sync".
  @override
  Future<List<PosOrder>> ordersOn(DateTime day, {required List<int> configIds}) async {
    final server = await _inner.ordersOn(day, configIds: configIds);
    final known = server.map((o) => o.uid).toSet();
    final d = DateTime(day.year, day.month, day.day);
    final queued = (await _store.all()).where((o) =>
        !known.contains(o.uid) &&
        configIds.contains(o.configId) &&
        DateTime(o.dateOrder.year, o.dateOrder.month, o.dateOrder.day) == d);
    return [...server, ...queued]..sort((a, b) => b.dateOrder.compareTo(a.dateOrder));
  }

  @override
  Future<PosOrder?> orderByUid(String uid) async {
    final queued = (await _store.all()).where((o) => o.uid == uid).firstOrNull;
    return queued ?? await _inner.orderByUid(uid);
  }

  @override
  Future<PosSession?> currentSession(int configId) => _inner.currentSession(configId);

  @override
  Future<PosSession> openSession(int configId, {required double openingCash}) =>
      _inner.openSession(configId, openingCash: openingCash);

  @override
  Future<void> closeSession(int sessionId,
          {required double countedCash, String? note}) =>
      _inner.closeSession(sessionId, countedCash: countedCash, note: note);
}

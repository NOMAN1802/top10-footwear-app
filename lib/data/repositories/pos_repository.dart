import '../../models/pos.dart';

/// Odoo refused the order (session closed, stock, network).
class PosSubmitException implements Exception {
  const PosSubmitException(this.code);

  /// `offline`, `duplicate`, `session_closed`.
  final String code;
  @override
  String toString() => 'PosSubmitException($code)';
}

/// Counter sessions and orders (TRD.md §4 Open counter / Sell / Close day).
abstract interface class PosRepository {
  /// The open (or opening) session for a counter, if any.
  Future<PosSession?> currentSession(int configId);

  Future<PosSession> openSession(int configId, {required double openingCash});

  /// Orders of an outlet's counters on a day, newest first.
  Future<List<PosOrder>> ordersOn(DateTime day, {required List<int> configIds});

  /// One bill by its POS uid, for exchange and return.
  Future<PosOrder?> orderByUid(String uid);

  /// `create_from_ui`. Throws [PosSubmitException] if it is not accepted;
  /// the offline queue in [PosRepositoryWithQueue] catches that.
  Future<PosOrder> submitOrder(PosOrder order);

  Future<void> closeSession(int sessionId,
      {required double countedCash, String? note});
}

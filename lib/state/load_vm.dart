import 'package:material_ui/material_ui.dart';

import '../data/local/snapshot_store.dart';

/// Base for screen view-models that load data from repositories.
abstract class LoadViewModel<T> extends ChangeNotifier {
  T? data;
  Object? error;
  bool loading = false;

  /// Set when the server could not be reached and part of [data] is the
  /// copy saved at this time (shown as "last updated hh:mm").
  DateTime? staleAt;
  bool _disposed = false;

  @protected
  Future<T> fetch();

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    try {
      final (v, at) = await StaleCollector.run(fetch);
      data = v;
      staleAt = at;
    } catch (e) {
      error = e;
    } finally {
      loading = false;
      _notify();
    }
  }

  void _notify() => notifyListeners();

  /// Safe after dispose (a slow load can finish after the screen closed).
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

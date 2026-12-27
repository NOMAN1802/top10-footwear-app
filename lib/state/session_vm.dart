import 'package:material_ui/material_ui.dart';

import '../data/repositories.dart';
import '../data/repositories/auth_repository.dart';
import '../models/pos.dart';
import '../models/stock.dart';
import '../models/user.dart';

/// Who is signed in, where, and in which language.
class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this.repos, {DateTime Function()? clock}) : _now = clock ?? DateTime.now;
  final Repositories repos;
  final DateTime Function() _now;

  /// Schema.md §3 step 5 / TRD.md §5: sign out after 12 hours.
  static const maxSignedIn = Duration(hours: 12);
  DateTime? signedInAt;

  Locale locale = const Locale('en');
  AppUser? user;
  List<Warehouse> outlets = const [];
  Warehouse? outlet;
  List<PosConfig> counters = const [];
  bool busy = false;
  String? errorCode;

  bool get signedIn => user != null && outlet != null;
  bool get bangla => locale.languageCode == 'bn';

  /// Counters whose data this user sees at the chosen outlet.
  List<int> get configIds {
    final u = user;
    if (u == null) return const [];
    final here = counters.map((c) => c.id);
    return u.roles.contains(Role.management) || u.roles.contains(Role.admin)
        ? here.toList()
        : here.where(u.allowedConfigIds.contains).toList();
  }

  /// Places whose staff, reports and purchases this user may see: every
  /// allowed one for head-office roles, the outlet signed in to otherwise.
  List<Warehouse> get places => (user?.wide ?? false) ? outlets : [?outlet];

  PosConfig? get counter {
    final ids = configIds;
    return counters.where((c) => ids.contains(c.id)).firstOrNull;
  }

  void setLocale(Locale l) {
    locale = l;
    notifyListeners();
  }

  /// Step 1: credentials. If only one outlet is allowed it is picked too.
  Future<void> signIn(String login, String password) async {
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      final u = await repos.auth.signIn(login: login, password: password);
      final list = await repos.auth.allowedOutlets(u);
      if (list.isEmpty) throw const AuthException('no_outlet');
      user = u;
      signedInAt = _now();
      outlets = list;
      final preferred = list.where((w) => w.isOutlet).toList();
      if (list.length == 1 || u.roles.contains(Role.admin)) {
        // The admin works on all outlets at once, so there is nothing to pick.
        await _useOutlet(list.first);
      } else if (preferred.length == 1 && u.sells) {
        await _useOutlet(preferred.single);
      }
    } on AuthException catch (e) {
      errorCode = e.code;
    } catch (_) {
      errorCode = 'network';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Step 2 (when more than one outlet is allowed).
  Future<void> pickOutlet(Warehouse w) async {
    busy = true;
    notifyListeners();
    await _useOutlet(w);
    busy = false;
    notifyListeners();
  }

  Future<void> _useOutlet(Warehouse w) async {
    outlet = w;
    counters = await repos.auth.countersAt(w.id);
  }

  /// Odoo said the session expired: back to Sign in without calling the
  /// server. Queued bills stay and are sent after the next sign-in.
  void expire() {
    if (user == null) return;
    errorCode = 'expired';
    user = null;
    outlet = null;
    outlets = const [];
    counters = const [];
    notifyListeners();
  }

  /// True once 12 hours have passed since sign-in.
  bool get timedOut =>
      user != null && signedInAt != null && _now().difference(signedInAt!) >= maxSignedIn;

  /// Signs out with a message when [timedOut]. Called every minute and when
  /// the app comes back to the front. Returns whether it signed out.
  Future<bool> enforceTimeout() async {
    if (!timedOut) return false;
    await signOut();
    errorCode = 'timeout';
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    try {
      await repos.auth.signOut();
    } catch (_) {
      // Offline: the server session ends on its own; sign out here anyway.
    }
    await repos.snapshots.clear();
    signedInAt = null;
    user = null;
    outlet = null;
    outlets = const [];
    counters = const [];
    notifyListeners();
  }
}

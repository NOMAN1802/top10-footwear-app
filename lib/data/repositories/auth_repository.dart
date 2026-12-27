import '../../models/pos.dart';
import '../../models/stock.dart';
import '../../models/user.dart';

class AuthException implements Exception {
  const AuthException(this.code);

  /// `bad_credentials`, `blocked`, `no_outlet`, `network`.
  final String code;
  @override
  String toString() => 'AuthException($code)';
}

/// Sign-in and the user's allowed outlets (Schema.md §3).
abstract interface class AuthRepository {
  /// `/web/session/authenticate` + read groups and allowed `pos.config`s.
  Future<AppUser> signIn({required String login, required String password});

  Future<void> signOut();

  /// Outlets (warehouses) the user may pick after sign-in.
  Future<List<Warehouse>> allowedOutlets(AppUser user);

  /// Counters (`pos.config`) at an outlet.
  Future<List<PosConfig>> countersAt(int warehouseId);
}

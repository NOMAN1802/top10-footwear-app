import '../../models/user.dart';

class AccessException implements Exception {
  const AccessException(this.code, [this.message]);

  /// `login_taken`, `not_allowed`, `addon_missing`, `odoo`.
  final String code;
  final String? message;
  @override
  String toString() => 'AccessException($code${message == null ? '' : ': $message'})';
}

/// App users, their role, outlets and switches (TRD.md §4 Users & access).
/// A change applies the next time that user signs in.
abstract interface class AccessRepository {
  /// Every app user, blocked ones included.
  Future<List<AppUser>> users();

  /// Creates (`uid == 0`, [password] needed) or updates a user.
  /// [employeeId] links a new login to that employee.
  Future<AppUser> save(AppUser user, {String? password, int? employeeId});

  Future<AppUser> setBlocked(int uid, bool blocked);
}

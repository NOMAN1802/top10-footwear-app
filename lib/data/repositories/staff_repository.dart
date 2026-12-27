import '../../models/staff.dart';

class StaffException implements Exception {
  const StaffException(this.code, [this.message]);

  /// `wrong_pin`, `no_employee`, `odoo`.
  final String code;
  final String? message;
  @override
  String toString() => 'StaffException($code${message == null ? '' : ': $message'})';
}

/// Employees and attendance (TRD.md §4 Staff).
abstract interface class StaffRepository {
  /// The employee linked to an app login, if there is one.
  Future<Employee?> employeeOfUser(int uid);

  /// Active employees, optionally only those at [warehouseIds].
  Future<List<Employee>> employees({List<int>? warehouseIds});
  Future<Employee?> employee(int id);

  /// Writes the editable details, and a new attendance PIN when given.
  Future<Employee> saveEmployee(Employee e, {String? newPin});
  Future<List<JobPosition>> jobs();
  Future<List<WorkSchedule>> schedules();

  /// Records checked in on days [from]–[to] inclusive.
  Future<List<AttendanceRecord>> attendance(List<int> employeeIds, DateTime from, DateTime to);

  /// Approved leave touching [from]–[to].
  Future<List<LeaveSpan>> leaves(List<int> employeeIds, DateTime from, DateTime to);

  /// Checks in, or out when already in. [pin] is needed for anyone but the
  /// signed-in user (outlet phone); throws `wrong_pin` if it doesn't match.
  Future<void> checkInOut(int employeeId, {String? pin});
}

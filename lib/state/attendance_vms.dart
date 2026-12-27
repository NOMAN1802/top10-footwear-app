import '../core/env.dart';
import '../data/local/snapshot_store.dart';
import '../data/repositories.dart';
import '../data/repositories/staff_repository.dart';
import '../models/staff.dart';
import '../models/stock.dart';
import 'load_vm.dart';
import 'session_vm.dart';

/// Employees at [places]. People with no outlet set are only shown to
/// roles that work across outlets, so that nobody goes missing.
Future<List<Employee>> employeesAt(Repositories repos, List<Warehouse> places,
    {required bool withUnplaced}) async {
  final ids = {for (final w in places) w.id};
  return (await repos.staff.employees(warehouseIds: withUnplaced ? null : ids.toList()))
      .where((e) => e.warehouseId == null ? withUnplaced : ids.contains(e.warehouseId))
      .toList();
}

/// [AttendanceDay]s of [people] from [from] to [to], oldest first.
Future<Map<int, List<AttendanceDay>>> attendanceDays(
    Repositories repos, List<Employee> people, DateTime from, DateTime to) async {
  final ids = [for (final e in people) e.id];
  final records = <int, List<AttendanceRecord>>{};
  for (final r in await repos.staff.attendance(ids, from, to)) {
    records.putIfAbsent(r.employeeId, () => []).add(r);
  }
  final leaves = <int, List<LeaveSpan>>{};
  for (final l in await repos.staff.leaves(ids, from, to)) {
    leaves.putIfAbsent(l.employeeId, () => []).add(l);
  }
  final now = repos.now();
  return {
    for (final e in people)
      e.id: [
        for (var d = dayOf(from); !d.isAfter(dayOf(to)); d = DateTime(d.year, d.month, d.day + 1))
          attendanceDay(e, d,
              records: records[e.id] ?? const [],
              leaves: leaves[e.id] ?? const [],
              now: now,
              graceMinutes: Env.lateGraceMinutes),
      ],
  };
}

/// The signed-in user's own attendance (AppFlow J8). Lives above the
/// router: Home, Close day and the menu all use it.
class MyAttendanceViewModel extends LoadViewModel<AttendanceDay?> {
  MyAttendanceViewModel(this.session);
  final SessionViewModel session;
  Repositories get _repos => session.repos;

  Employee? me;
  bool loaded = false;
  bool busy = false;

  /// `offline` or `odoo` after a check-in that didn't go through.
  String? errorCode;
  bool _open = false;

  /// Checked in and not out again.
  bool get checkedIn => _open;

  /// The counter opens only after check-in. When attendance can't be read
  /// (offline) or the login has no employee, selling is never blocked.
  bool get mustCheckIn => loaded && error == null && me != null && !_open;

  @override
  Future<AttendanceDay?> fetch() async {
    final uid = session.user!.uid;
    final e = await _repos.staff.employeeOfUser(uid);
    AttendanceDay? day;
    var open = false;
    if (e != null) {
      final now = _repos.now();
      final records = await _repos.staff.attendance([e.id], now, now);
      open = records.any((r) => r.checkOut == null);
      day = attendanceDay(e, now,
          records: records,
          leaves: await _repos.staff.leaves([e.id], now, now),
          now: now,
          graceMinutes: Env.lateGraceMinutes);
    }
    if (session.user?.uid == uid) {
      me = e;
      _open = open;
    }
    return day;
  }

  @override
  Future<void> load() async {
    await super.load();
    loaded = true;
    notifyListeners();
  }

  /// Checks in, or out when already in.
  Future<bool> toggle() async {
    final e = me;
    if (e == null || busy) return false;
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      await _repos.staff.checkInOut(e.id);
      await load();
      return true;
    } catch (x) {
      errorCode = isOffline(x) ? 'offline' : 'odoo';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// After Close day. A failure must not keep the counter from closing.
  Future<void> checkOutIfIn() async {
    if (_open) await toggle();
  }

  void reset() {
    data = null;
    error = null;
    me = null;
    _open = false;
    loaded = false;
    errorCode = null;
    notifyListeners();
  }
}

class StaffDay {
  const StaffDay(this.employee, this.days);
  final Employee employee;
  final List<AttendanceDay> days;
  AttendanceDay get today => days.last;
  AttendanceTotals get totals => AttendanceTotals(days);
}

enum AttendanceRange { today, week, month }

/// Attendance of others: today, this week or this month (AppFlow J8).
class AttendanceViewModel extends LoadViewModel<List<StaffDay>> {
  AttendanceViewModel(this.repos, {required this.places, required this.withUnplaced});
  final Repositories repos;
  final List<Warehouse> places;
  final bool withUnplaced;
  AttendanceRange range = AttendanceRange.today;

  /// null = every place in [places].
  Warehouse? picked;

  DateTime get to => dayOf(repos.now());
  DateTime get from => switch (range) {
        AttendanceRange.today => to,
        AttendanceRange.week => DateTime(to.year, to.month, to.day - to.weekday + 1),
        AttendanceRange.month => DateTime(to.year, to.month),
      };

  @override
  Future<List<StaffDay>> fetch() async {
    final people = await employeesAt(repos, picked == null ? places : [picked!],
        withUnplaced: withUnplaced && picked == null);
    final days = await attendanceDays(repos, people, from, to);
    return [for (final e in people) StaffDay(e, days[e.id]!)];
  }

  void setRange(AttendanceRange r) {
    range = r;
    data = null;
    load();
  }

  void pick(Warehouse? w) {
    picked = w;
    data = null;
    load();
  }
}

/// Everyone at the outlet, for check-in on the shared phone.
class StaffCheckInViewModel extends LoadViewModel<List<StaffDay>> {
  StaffCheckInViewModel(this.repos, {required this.place});
  final Repositories repos;
  final Warehouse place;

  @override
  Future<List<StaffDay>> fetch() async {
    final people = await employeesAt(repos, [place], withUnplaced: false);
    final now = repos.now();
    final days = await attendanceDays(repos, people, now, now);
    return [for (final e in people) StaffDay(e, days[e.id]!)];
  }

  /// Null when it worked, else `wrong_pin`, `offline` or `odoo`.
  Future<String?> checkInOut(Employee e, String pin) async {
    try {
      await repos.staff.checkInOut(e.id, pin: pin);
    } on StaffException catch (x) {
      return x.code == 'wrong_pin' ? 'wrong_pin' : 'odoo';
    } catch (x) {
      return isOffline(x) ? 'offline' : 'odoo';
    }
    await load();
    return null;
  }
}

/// One person's month: donut, calendar and recent days.
class PersonMonthViewModel extends LoadViewModel<StaffDay> {
  PersonMonthViewModel(this.repos, {required this.employeeId})
      : month = DateTime(repos.now().year, repos.now().month);
  final Repositories repos;
  final int employeeId;
  DateTime month;
  AttendanceDay? selected;

  bool get isCurrent {
    final n = repos.now();
    return month.year == n.year && month.month == n.month;
  }

  @override
  Future<StaffDay> fetch() async {
    final e = await repos.staff.employee(employeeId);
    if (e == null) throw const StaffException('no_employee');
    final days = await attendanceDays(
        repos, [e], month, DateTime(month.year, month.month + 1, 0));
    return StaffDay(e, days[e.id]!);
  }

  void shiftMonth(int by) {
    month = DateTime(month.year, month.month + by);
    selected = null;
    load();
  }

  void select(AttendanceDay d) {
    selected = selected?.date == d.date ? null : d;
    notifyListeners();
  }
}

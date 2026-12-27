import 'dart:math';

import '../../models/staff.dart';
import '../../models/user.dart';
import '../repositories/access_repository.dart';
import '../repositories/staff_repository.dart';
import '../local/snapshot_store.dart';
import 'mock_db.dart';

const _all = [1, 2, 3, 4];

/// Demo logins, password 1234. `cashier`, `manager`, `purchase`,
/// `management` and `admin` are the five to try; the rest fill the list.
const seedUsers = <AppUser>[
  AppUser(uid: 6, name: 'Rahim Uddin', login: 'cashier', roles: {Role.cashier},
      allowedConfigIds: [1], allowedWarehouseIds: [1]),
  AppUser(uid: 7, name: 'Nasrin Akter', login: 'manager', roles: {Role.outletManager},
      allowedConfigIds: [1], allowedWarehouseIds: [1]),
  AppUser(uid: 8, name: 'Kamal Hossain', login: 'purchase', roles: {Role.purchaseOfficer},
      allowedConfigIds: [], allowedWarehouseIds: _all),
  AppUser(uid: 9, name: 'Farhana Chowdhury', login: 'management', roles: {Role.management},
      allowedConfigIds: [1, 2, 3], allowedWarehouseIds: _all),
  AppUser(uid: 10, name: 'Arif Kabir', login: 'admin', roles: {Role.admin},
      allowedConfigIds: [1, 2, 3], allowedWarehouseIds: _all),
  AppUser(uid: 11, name: 'Mahmud Hasan', login: 'mahmud.gul', roles: {Role.outletManager},
      allowedConfigIds: [2], allowedWarehouseIds: [2]),
  AppUser(uid: 12, name: 'Shirin Sultana', login: 'shirin.gul', roles: {Role.cashier},
      allowedConfigIds: [2], allowedWarehouseIds: [2]),
  AppUser(uid: 13, name: 'Rubel Ahmed', login: 'rubel.gul', roles: {Role.cashier},
      allowedConfigIds: [2], allowedWarehouseIds: [2]),
  AppUser(uid: 14, name: 'Selina Parvin', login: 'selina.mir', roles: {Role.outletManager},
      allowedConfigIds: [3], allowedWarehouseIds: [3]),
  AppUser(uid: 15, name: 'Imran Hossain', login: 'imran.mir', roles: {Role.cashier},
      allowedConfigIds: [3], allowedWarehouseIds: [3]),
  AppUser(uid: 16, name: 'Liton Barua', login: 'liton.mir', roles: {Role.cashier},
      allowedConfigIds: [3], allowedWarehouseIds: [3], active: false),
];

/// Employees, shifts, leave and attendance in Odoo 13 shapes. Past days are
/// seeded per person and day, so every build shows the same history.
class MockStaff {
  MockStaff(this.now) {
    _build();
  }
  final DateTime Function() now;

  static const defaultPin = '1234';

  final jobs = const <JobPosition>[
    JobPosition(id: 1, name: 'Outlet manager'),
    JobPosition(id: 2, name: 'Cashier'),
    JobPosition(id: 3, name: 'Salesman'),
    JobPosition(id: 4, name: 'Store keeper'),
    JobPosition(id: 5, name: 'Purchase officer'),
    JobPosition(id: 6, name: 'Director'),
    JobPosition(id: 7, name: 'IT admin'),
  ];

  final schedules = const <WorkSchedule>[
    WorkSchedule(id: 1, name: 'Outlet day shift', startMinute: 600, endMinute: 1140, offDays: {DateTime.friday}),
    WorkSchedule(id: 2, name: 'Outlet evening shift', startMinute: 720, endMinute: 1260, offDays: {DateTime.tuesday}),
    WorkSchedule(id: 3, name: 'Warehouse', startMinute: 540, endMinute: 1080, offDays: {DateTime.friday}),
  ];

  final employees = <Employee>[];
  final pins = <int, String>{};

  void _build() {
    // name, job, warehouse, schedule, app login
    const rows = <(String, int, int, int, int?)>[
      ('Nasrin Akter', 1, 1, 1, 7),
      ('Rahim Uddin', 2, 1, 1, 6),
      ('Sumon Khan', 3, 1, 1, null),
      ('Tania Islam', 3, 1, 1, null),
      ('Mitu Rani', 3, 1, 2, null),
      ('Kamal Biswas', 3, 1, 2, null),
      ('Shakil Mahmud', 3, 1, 1, null),
      ('Jahid Mia', 4, 1, 1, null),
      ('Mahmud Hasan', 1, 2, 1, 11),
      ('Shirin Sultana', 2, 2, 1, 12),
      ('Rubel Ahmed', 2, 2, 2, 13),
      ('Popy Akter', 3, 2, 1, null),
      ('Nayeem Islam', 3, 2, 2, null),
      ('Sadia Afrin', 3, 2, 1, null),
      ('Masud Rana', 3, 2, 2, null),
      ('Selina Parvin', 1, 3, 1, 14),
      ('Imran Hossain', 2, 3, 1, 15),
      ('Liton Barua', 2, 3, 2, 16),
      ('Bristi Saha', 3, 3, 1, null),
      ('Faruk Hossain', 3, 3, 2, null),
      ('Moushumi Das', 3, 3, 1, null),
      ('Ripon Mia', 3, 3, 2, null),
      ('Tuhin Ahmed', 3, 3, 1, null),
      ('Yasmin Begum', 3, 3, 2, null),
      ('Kamal Hossain', 5, 4, 3, 8),
      ('Farhana Chowdhury', 6, 4, 3, 9),
      ('Arif Kabir', 7, 4, 3, 10),
      ('Abdul Karim', 4, 4, 3, null),
      ('Babul Sarker', 4, 4, 3, null),
      ('Delwar Hossain', 4, 4, 3, null),
      ('Nurul Amin', 4, 4, 3, null),
    ];
    final managers = {
      for (final (i, r) in rows.indexed) if (r.$2 == 1) r.$3: (i + 1, r.$1),
    };
    for (final (i, r) in rows.indexed) {
      final id = i + 1;
      final mgr = r.$2 == 1 || r.$3 == 4 ? (26, 'Farhana Chowdhury') : managers[r.$3]!;
      employees.add(Employee(
        id: id,
        name: r.$1,
        code: 'EMP-${(id * 3 + 9).toString().padLeft(4, '0')}',
        job: jobs[r.$2 - 1],
        warehouseId: r.$3,
        phone: '017${(12345678 + id * 7919131) % 100000000}'.padRight(11, '0'),
        joined: DateTime(2023 + id % 3, 1 + id * 5 % 12, 1 + id * 11 % 28),
        schedule: schedules[r.$4 - 1],
        managerId: mgr.$1 == id ? null : mgr.$1,
        managerName: mgr.$1 == id ? null : mgr.$2,
        userId: r.$5,
      ));
    }
  }

  int _seed(int id, DateTime d) => id * 7919 + d.difference(DateTime(2020)).inHours ~/ 24 * 31;

  /// About one person in three takes one or two days off a month.
  List<LeaveSpan> leavesIn(int employeeId, DateTime month) {
    final rng = Random(employeeId * 104729 + month.year * 12 + month.month);
    if (rng.nextInt(3) != 0) return const [];
    final from = DateTime(month.year, month.month, 2 + rng.nextInt(25));
    return [
      LeaveSpan(
        employeeId: employeeId,
        from: from,
        to: DateTime(from.year, from.month, from.day + rng.nextInt(2)),
        name: rng.nextBool() ? 'Casual leave' : 'Sick leave',
      ),
    ];
  }

  /// Days changed by a check-in or check-out in the app.
  final _edited = <(int, DateTime), List<AttendanceRecord>>{};
  int _nextId = 900000;

  List<AttendanceRecord> recordsOn(Employee e, DateTime day) {
    final d = dayOf(day), t = now();
    final edited = _edited[(e.id, d)];
    if (edited != null) return edited;
    if (d.isAfter(dayOf(t)) || (e.joined?.isAfter(d) ?? false)) return const [];
    // The demo logins start the day not checked in, so it can be tried.
    if (d == dayOf(t) && e.userId != null && e.userId! <= 10) return const [];
    final s = e.schedule!;
    if (s.offDays.contains(d.weekday)) return const [];
    if (leavesIn(e.id, d).any((l) => l.covers(d))) return const [];
    final rng = Random(_seed(e.id, d));
    final roll = rng.nextInt(100);
    if (roll < 4) return const [];
    final late = roll < 13;
    final inAt = d.add(Duration(minutes: s.startMinute + (late ? 12 + rng.nextInt(34) : rng.nextInt(26) - 19)));
    final outAt = d.add(Duration(minutes: s.endMinute + rng.nextInt(22) - 3));
    if (inAt.isAfter(t)) return const [];
    return [
      AttendanceRecord(
        id: _seed(e.id, d),
        employeeId: e.id,
        checkIn: inAt,
        checkOut: outAt.isAfter(t) ? null : outAt,
      ),
    ];
  }

  /// Odoo's `attendance_manual`: in when out, out when in.
  void toggle(Employee e) {
    final t = now(), key = (e.id, dayOf(t));
    final list = [...recordsOn(e, t)];
    final open = list.indexWhere((r) => r.checkOut == null);
    if (open >= 0) {
      final r = list[open];
      list[open] = AttendanceRecord(id: r.id, employeeId: e.id, checkIn: r.checkIn, checkOut: t);
    } else {
      list.add(AttendanceRecord(id: _nextId++, employeeId: e.id, checkIn: t));
    }
    _edited[key] = list;
  }
}

class MockStaffRepository implements StaffRepository {
  MockStaffRepository(this.db);
  final MockDb db;
  MockStaff get _s => db.staff;

  Future<T> _live<T>(T Function() f) => Future.delayed(const Duration(milliseconds: 120),
      () => db.offline ? throw const OfflineException() : f());

  Iterable<DateTime> _days(DateTime from, DateTime to) sync* {
    for (var d = dayOf(from); !d.isAfter(dayOf(to)); d = DateTime(d.year, d.month, d.day + 1)) {
      yield d;
    }
  }

  @override
  Future<Employee?> employeeOfUser(int uid) =>
      _live(() => _s.employees.where((e) => e.userId == uid).firstOrNull);

  @override
  Future<List<Employee>> employees({List<int>? warehouseIds}) => _live(() => _s.employees
      .where((e) => warehouseIds == null || warehouseIds.contains(e.warehouseId))
      .toList());

  @override
  Future<Employee?> employee(int id) =>
      _live(() => _s.employees.where((e) => e.id == id).firstOrNull);

  @override
  Future<Employee> saveEmployee(Employee e, {String? newPin}) => _live(() {
        final i = _s.employees.indexWhere((x) => x.id == e.id);
        if (i < 0) throw const StaffException('no_employee');
        _s.employees[i] = e;
        if (newPin != null) _s.pins[e.id] = newPin;
        return e;
      });

  @override
  Future<List<JobPosition>> jobs() => _live(() => _s.jobs);

  @override
  Future<List<WorkSchedule>> schedules() => _live(() => _s.schedules);

  @override
  Future<List<AttendanceRecord>> attendance(List<int> employeeIds, DateTime from, DateTime to) =>
      _live(() => [
            for (final e in _s.employees)
              if (employeeIds.contains(e.id))
                for (final d in _days(from, to)) ..._s.recordsOn(e, d),
          ]);

  @override
  Future<List<LeaveSpan>> leaves(List<int> employeeIds, DateTime from, DateTime to) => _live(() => [
        for (final id in employeeIds)
          // A span can start in the month before.
          for (var m = DateTime(from.year, from.month - 1); !m.isAfter(to); m = DateTime(m.year, m.month + 1))
            ..._s.leavesIn(id, m),
      ]);

  @override
  Future<void> checkInOut(int employeeId, {String? pin}) => _live(() {
        final e = _s.employees.where((e) => e.id == employeeId).firstOrNull;
        if (e == null) throw const StaffException('no_employee');
        if (pin != null && pin != (_s.pins[e.id] ?? MockStaff.defaultPin)) {
          throw const StaffException('wrong_pin');
        }
        _s.toggle(e);
      });
}

class MockAccessRepository implements AccessRepository {
  MockAccessRepository(this.db);
  final MockDb db;

  Future<T> _live<T>(T Function() f) => Future.delayed(const Duration(milliseconds: 120),
      () => db.offline ? throw const OfflineException() : f());

  @override
  Future<List<AppUser>> users() => _live(() => [...db.users]);

  @override
  Future<AppUser> save(AppUser user, {String? password, int? employeeId}) => _live(() {
        final login = user.login.trim().toLowerCase();
        if (db.users.any((u) => u.login == login && u.uid != user.uid)) {
          throw const AccessException('login_taken');
        }
        final isNew = user.uid == 0;
        final u = user.copyWith(
          uid: isNew ? db.users.fold<int>(0, (m, x) => max(m, x.uid)) + 1 : user.uid,
          login: login,
          // Counters follow the outlets.
          allowedConfigIds: [
            for (final c in db.configs) if (user.allowedWarehouseIds.contains(c.warehouseId)) c.id,
          ],
        );
        if (isNew) {
          db.users.add(u);
        } else {
          db.users[db.users.indexWhere((x) => x.uid == u.uid)] = u;
        }
        if (password != null) db.passwords[u.uid] = password;
        if (employeeId != null) {
          final list = db.staff.employees;
          final i = list.indexWhere((e) => e.id == employeeId);
          if (i >= 0) list[i] = list[i].copyWith(userId: u.uid);
        }
        return u;
      });

  @override
  Future<AppUser> setBlocked(int uid, bool blocked) => _live(() {
        final i = db.users.indexWhere((u) => u.uid == uid);
        return db.users[i] = db.users[i].copyWith(active: !blocked);
      });
}

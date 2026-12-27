import '../../models/staff.dart';
import '../../models/user.dart';
import '../repositories/staff_repository.dart';
import 'odoo_client.dart';
import 'odoo_context.dart';
import 'odoo_fields.dart';

/// Employees and attendance per TRD.md §4 Staff.
///
/// Odoo 13 specifics:
/// - Users without HR rights read `hr.employee` through `hr.employee.public`,
///   which has no badge ID, so `barcode` is only asked for when the user may
///   see employee details.
/// - Check-in and check-out use `attendance_manual`, the kiosk method: Odoo
///   compares the PIN itself, the app never reads it.
/// - Outlet = the warehouse whose address is the work address; where several
///   warehouses share one address, the department with the outlet's name.
class OdooStaffRepository implements StaffRepository {
  OdooStaffRepository(this.ctx, {this.joinField});
  final OdooContext ctx;

  /// Odoo 13 has no joining date on the employee without the Contracts app;
  /// set this to the client's field (e.g. `x_join_date`) once agreed.
  final String? joinField;
  OdooClient get _c => ctx.client;

  Map<int, int>? _whOfPartner;

  /// partner id → warehouse id, for addresses used by exactly one warehouse.
  Future<Map<int, int>> _addresses() async {
    if (_whOfPartner != null) return _whOfPartner!;
    final rows = await _c.searchRead('stock.warehouse', fields: ['id', 'partner_id'], order: 'id');
    final by = <int, List<int>>{};
    for (final r in rows) {
      final p = m2oId(r['partner_id']);
      if (p != null) by.putIfAbsent(p, () => []).add(r['id'] as int);
    }
    return _whOfPartner = {for (final e in by.entries) if (e.value.length == 1) e.key: e.value.single};
  }

  Future<Map<int, WorkSchedule>> _calendars() async {
    final cals = await _c.searchRead('resource.calendar', fields: ['id', 'name'], order: 'id');
    final hours = await _c.searchRead('resource.calendar.attendance',
        domain: [['calendar_id', 'in', [for (final c in cals) c['id']]]],
        fields: ['calendar_id', 'dayofweek', 'hour_from', 'hour_to']);
    final out = <int, WorkSchedule>{};
    for (final c in cals) {
      final mine = hours.where((h) => m2oId(h['calendar_id']) == c['id']).toList();
      if (mine.isEmpty) continue;
      int minutes(Object? h) => (dbl(h) * 60).round();
      final works = {for (final h in mine) int.parse(h['dayofweek'] as String) + 1};
      out[c['id'] as int] = WorkSchedule(
        id: c['id'] as int,
        name: c['name'] as String,
        startMinute: mine.map((h) => minutes(h['hour_from'])).reduce((a, b) => a < b ? a : b),
        endMinute: mine.map((h) => minutes(h['hour_to'])).reduce((a, b) => a > b ? a : b),
        offDays: {for (var d = 1; d <= 7; d++) if (!works.contains(d)) d},
      );
    }
    return out;
  }

  Future<List<Employee>> _read(List<dynamic> domain) async {
    final details = ctx.user?.can(AppFunction.employeeDetails) ?? false;
    final rows = await _c.searchRead('hr.employee', domain: domain, fields: [
      'id', 'name', 'job_id', 'job_title', 'address_id', 'department_id', 'mobile_phone',
      'resource_calendar_id', 'parent_id', 'user_id',
      if (details) 'barcode',
      if (details) ?joinField,
    ], order: 'name');
    if (rows.isEmpty) return const [];
    final whs = await _addresses();
    final cals = await _calendars();
    return [
      for (final r in rows)
        Employee(
          id: r['id'] as int,
          name: r['name'] as String,
          code: str(r['barcode']) ?? '',
          job: m2oId(r['job_id']) == null
              ? (str(r['job_title']) == null ? null : JobPosition(id: 0, name: r['job_title'] as String))
              : JobPosition(id: m2oId(r['job_id'])!, name: m2oName(r['job_id']) ?? ''),
          warehouseId: whs[m2oId(r['address_id'])] ??
              ctx.warehouses.where((w) => w.name == m2oName(r['department_id'])).firstOrNull?.id,
          phone: str(r['mobile_phone']),
          joined: joinField == null || str(r[joinField]) == null
              ? null
              : DateTime.parse(r[joinField] as String),
          schedule: cals[m2oId(r['resource_calendar_id'])],
          managerId: m2oId(r['parent_id']),
          managerName: m2oName(r['parent_id']),
          userId: m2oId(r['user_id']),
        ),
    ];
  }

  @override
  Future<Employee?> employeeOfUser(int uid) async =>
      (await _read([['user_id', '=', uid]])).firstOrNull;

  @override
  Future<List<Employee>> employees({List<int>? warehouseIds}) async {
    final all = await _read(const []);
    return warehouseIds == null
        ? all
        : all.where((e) => warehouseIds.contains(e.warehouseId)).toList();
  }

  @override
  Future<Employee?> employee(int id) async => (await _read([['id', '=', id]])).firstOrNull;

  @override
  Future<List<JobPosition>> jobs() async => [
        for (final r in await _c.searchRead('hr.job', fields: ['id', 'name'], order: 'name'))
          JobPosition(id: r['id'] as int, name: r['name'] as String),
      ];

  @override
  Future<List<WorkSchedule>> schedules() async => (await _calendars()).values.toList();

  @override
  Future<Employee> saveEmployee(Employee e, {String? newPin}) async {
    final partner = (await _addresses())
        .entries
        .where((x) => x.value == e.warehouseId)
        .map((x) => x.key)
        .firstOrNull;
    Map<String, dynamic> outlet = const {};
    if (partner != null) {
      outlet = {'address_id': partner};
    } else if (e.warehouseId != null) {
      final name = ctx.warehouses.where((w) => w.id == e.warehouseId).firstOrNull?.name;
      final dep = await _c.searchRead('hr.department',
          domain: [['name', '=', name]], fields: ['id'], limit: 1);
      if (dep.isEmpty) {
        throw StaffException('odoo', 'No work address or department for $name');
      }
      outlet = {'department_id': dep.single['id']};
    }
    try {
      await _c.write('hr.employee', [e.id], {
        'name': e.name,
        if (e.job != null && e.job!.id != 0) ...{'job_id': e.job!.id, 'job_title': e.job!.name},
        ...outlet,
        'mobile_phone': e.phone ?? false,
        if (e.schedule != null) 'resource_calendar_id': e.schedule!.id,
        'parent_id': e.managerId ?? false,
        'pin': ?newPin,
      });
    } on OdooException catch (x) {
      throw StaffException('odoo', x.message);
    }
    return (await employee(e.id))!;
  }

  @override
  Future<List<AttendanceRecord>> attendance(
      List<int> employeeIds, DateTime from, DateTime to) async {
    if (employeeIds.isEmpty) return const [];
    final end = DateTime(to.year, to.month, to.day + 1);
    final rows = await _c.searchRead('hr.attendance',
        domain: [
          ['employee_id', 'in', employeeIds],
          ['check_in', '>=', toOdooDate(dayOf(from))],
          ['check_in', '<', toOdooDate(end)],
        ],
        fields: ['id', 'employee_id', 'check_in', 'check_out'],
        order: 'check_in');
    return [
      for (final r in rows)
        AttendanceRecord(
          id: r['id'] as int,
          employeeId: m2oId(r['employee_id'])!,
          checkIn: odooDate(r['check_in'])!,
          checkOut: odooDate(r['check_out']),
        ),
    ];
  }

  @override
  Future<List<LeaveSpan>> leaves(List<int> employeeIds, DateTime from, DateTime to) async {
    if (employeeIds.isEmpty) return const [];
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final List<Map<String, dynamic>> rows;
    try {
      rows = await _c.searchRead('hr.leave',
          domain: [
            ['employee_id', 'in', employeeIds],
            ['state', '=', 'validate'],
            ['request_date_from', '<=', day(to)],
            ['request_date_to', '>=', day(from)],
          ],
          fields: ['employee_id', 'request_date_from', 'request_date_to', 'holiday_status_id']);
    } on OdooException catch (e) {
      // Time Off may not be installed (PRD.md §7): nobody shows "On leave".
      if (e.sessionExpired) rethrow;
      return const [];
    }
    return [
      for (final r in rows)
        LeaveSpan(
          employeeId: m2oId(r['employee_id'])!,
          from: DateTime.parse(r['request_date_from'] as String),
          to: DateTime.parse(r['request_date_to'] as String),
          name: m2oName(r['holiday_status_id']) ?? '',
        ),
    ];
  }

  @override
  Future<void> checkInOut(int employeeId, {String? pin}) async {
    final Object? r;
    try {
      r = await _c.call('hr.employee', 'attendance_manual', [
        [employeeId],
        'hr_attendance.hr_attendance_action_my_attendances',
        ?pin,
      ]);
    } on OdooException catch (e) {
      throw StaffException('odoo', e.message);
    }
    if (r is Map && r['warning'] != null) throw const StaffException('wrong_pin');
  }
}

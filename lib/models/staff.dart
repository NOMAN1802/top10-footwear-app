/// Employees and attendance (Schema.md §1 Staff, §2).
library;

/// `hr.job`
class JobPosition {
  const JobPosition({required this.id, required this.name});
  final int id;
  final String name;
}

/// `resource.calendar`: one shift a day and the weekly days off.
class WorkSchedule {
  const WorkSchedule({
    required this.id,
    required this.name,
    required this.startMinute,
    required this.endMinute,
    required this.offDays,
  });
  final int id;
  final String name;

  /// Minutes after midnight, e.g. 600 = 10:00.
  final int startMinute;
  final int endMinute;

  /// `DateTime.weekday` values (5 = Friday).
  final Set<int> offDays;

  static String _hm(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  String get shift => '${_hm(startMinute)} – ${_hm(endMinute)}';
}

/// `hr.employee`
class Employee {
  const Employee({
    required this.id,
    required this.name,
    this.code = '',
    this.job,
    this.warehouseId,
    this.phone,
    this.joined,
    this.schedule,
    this.managerId,
    this.managerName,
    this.userId,
  });
  final int id;
  final String name;

  /// Employee ID, e.g. EMP-0031 (`barcode`, the badge ID in Odoo).
  final String code;
  final JobPosition? job;

  /// Outlet: the warehouse whose address is the `address_id` (work address).
  final int? warehouseId;
  final String? phone;
  final DateTime? joined;
  final WorkSchedule? schedule;
  final int? managerId;
  final String? managerName;

  /// `user_id`: the app login, if any.
  final int? userId;

  String get initials {
    final p = name.trim().split(RegExp(r'\s+'));
    return p.take(2).map((w) => w.isEmpty ? '' : String.fromCharCode(w.runes.first)).join().toUpperCase();
  }

  Employee copyWith({
    String? name,
    JobPosition? job,
    int? warehouseId,
    String? phone,
    WorkSchedule? schedule,
    int? managerId,
    String? managerName,
    int? userId,
  }) =>
      Employee(
        id: id,
        name: name ?? this.name,
        code: code,
        job: job ?? this.job,
        warehouseId: warehouseId ?? this.warehouseId,
        phone: phone ?? this.phone,
        joined: joined,
        schedule: schedule ?? this.schedule,
        managerId: managerId ?? this.managerId,
        managerName: managerName ?? this.managerName,
        userId: userId ?? this.userId,
      );
}

/// `hr.attendance`: one check-in and its check-out.
class AttendanceRecord {
  const AttendanceRecord({required this.id, required this.employeeId, required this.checkIn, this.checkOut});
  final int id;
  final int employeeId;
  final DateTime checkIn;
  final DateTime? checkOut;
}

/// Approved leave from Time Off (`hr.leave`, `state = validate`), whole days.
class LeaveSpan {
  const LeaveSpan({required this.employeeId, required this.from, required this.to, required this.name});
  final int employeeId;
  final DateTime from;
  final DateTime to;
  final String name;

  bool covers(DateTime day) => !day.isBefore(dayOf(from)) && !day.isAfter(dayOf(to));
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// `pending`: the shift hasn't started (or the day hasn't come).
enum DayStatus { present, late, absent, leave, off, pending }

/// One person's day, worked out from records, schedule and leave.
class AttendanceDay {
  const AttendanceDay({
    required this.date,
    required this.status,
    this.checkIn,
    this.checkOut,
    this.lateMinutes = 0,
    this.worked = Duration.zero,
    this.leaveName,
  });
  final DateTime date;
  final DayStatus status;
  final DateTime? checkIn;

  /// Null while checked in, or when the check-out was forgotten.
  final DateTime? checkOut;

  /// Minutes after the shift start (shown when [status] is late).
  final int lateMinutes;
  final Duration worked;
  final String? leaveName;

  bool get came => status == DayStatus.present || status == DayStatus.late;
}

/// Works out one day. [graceMinutes] is how long after the shift start a
/// check-in still counts as on time (PRD.md §7, to confirm with the client).
AttendanceDay attendanceDay(
  Employee e,
  DateTime day, {
  required Iterable<AttendanceRecord> records,
  required Iterable<LeaveSpan> leaves,
  required DateTime now,
  required int graceMinutes,
}) {
  final d = dayOf(day), today = dayOf(now);
  final mine = records.where((r) => r.employeeId == e.id && dayOf(r.checkIn) == d).toList()
    ..sort((a, b) => a.checkIn.compareTo(b.checkIn));
  final s = e.schedule;
  if (mine.isNotEmpty) {
    var worked = Duration.zero;
    for (final r in mine) {
      final end = r.checkOut ?? (d == today ? now : null);
      if (end != null && end.isAfter(r.checkIn)) worked += end.difference(r.checkIn);
    }
    final first = mine.first.checkIn;
    final offDay = s == null || s.offDays.contains(d.weekday);
    final mins = offDay ? 0 : first.hour * 60 + first.minute - s.startMinute;
    return AttendanceDay(
      date: d,
      status: mins > graceMinutes ? DayStatus.late : DayStatus.present,
      checkIn: first,
      checkOut: mine.last.checkOut,
      lateMinutes: mins > graceMinutes ? mins : 0,
      worked: worked,
    );
  }
  if (e.joined != null && d.isBefore(dayOf(e.joined!))) {
    return AttendanceDay(date: d, status: DayStatus.off);
  }
  if (s != null && s.offDays.contains(d.weekday)) {
    return AttendanceDay(date: d, status: DayStatus.off);
  }
  final leave = leaves.where((l) => l.employeeId == e.id && l.covers(d)).firstOrNull;
  if (leave != null) {
    return AttendanceDay(date: d, status: DayStatus.leave, leaveName: leave.name);
  }
  final notYet = d.isAfter(today) ||
      (d == today && (s == null || now.hour * 60 + now.minute <= s.startMinute + graceMinutes));
  return AttendanceDay(date: d, status: notYet ? DayStatus.pending : DayStatus.absent);
}

/// Days counted by status, for the donuts and lists.
class AttendanceTotals {
  AttendanceTotals(Iterable<AttendanceDay> days) {
    for (final d in days) {
      counts[d.status] = (counts[d.status] ?? 0) + 1;
      worked += d.worked;
    }
  }
  final Map<DayStatus, int> counts = {};
  Duration worked = Duration.zero;

  int of(DayStatus s) => counts[s] ?? 0;

  /// Days this person was expected (or came) so far.
  int get workDays =>
      of(DayStatus.present) + of(DayStatus.late) + of(DayStatus.absent) + of(DayStatus.leave);
}

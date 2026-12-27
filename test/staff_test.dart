import 'package:flutter_test/flutter_test.dart';
import 'package:top10_footwear/data/mock/mock_db.dart';
import 'package:top10_footwear/data/repositories.dart';
import 'package:top10_footwear/models/staff.dart';
import 'package:top10_footwear/models/user.dart';
import 'package:top10_footwear/state/attendance_vms.dart';
import 'package:top10_footwear/state/session_vm.dart';
import 'package:top10_footwear/state/staff_vms.dart';

void main() {
  final now = DateTime(2026, 12, 7, 15, 30); // a Monday
  late MockDb db;
  late Repositories r;
  setUp(() {
    db = MockDb(clock: () => now);
    r = Repositories.mock(db);
  });

  group('one day', () {
    const shift = WorkSchedule(
        id: 1, name: 'Day', startMinute: 600, endMinute: 1140, offDays: {DateTime.friday});
    const e = Employee(id: 1, name: 'A B', schedule: shift);
    AttendanceDay day(DateTime d,
            {DateTime? at, DateTime? checkIn, DateTime? checkOut, List<LeaveSpan> leaves = const []}) =>
        attendanceDay(e, d,
            records: [
              if (checkIn != null)
                AttendanceRecord(id: 1, employeeId: 1, checkIn: checkIn, checkOut: checkOut),
            ],
            leaves: leaves,
            now: at ?? now,
            graceMinutes: 10);
    final mon = DateTime(2026, 12, 7);

    test('on time up to the grace minutes, then late from the shift start', () {
      expect(day(mon, checkIn: DateTime(2026, 12, 7, 10, 10)).status, DayStatus.present);
      final late = day(mon, checkIn: DateTime(2026, 12, 7, 10, 22));
      expect(late.status, DayStatus.late);
      expect(late.lateMinutes, 22);
      expect(late.worked, const Duration(hours: 5, minutes: 8), reason: 'still in: until now');
    });

    test('forgotten check-out counts no hours on a past day', () {
      final d = day(DateTime(2026, 12, 6), checkIn: DateTime(2026, 12, 6, 10));
      expect(d.status, DayStatus.present);
      expect(d.worked, Duration.zero);
    });

    test('absent, leave, day off and not due yet', () {
      expect(day(mon).status, DayStatus.absent);
      expect(day(mon, at: DateTime(2026, 12, 7, 10, 5)).status, DayStatus.pending);
      expect(day(DateTime(2026, 12, 4)).status, DayStatus.off);
      expect(day(DateTime(2026, 12, 8)).status, DayStatus.pending);
      final leave = LeaveSpan(employeeId: 1, from: mon, to: mon, name: 'Sick');
      expect(day(mon, leaves: [leave]).status, DayStatus.leave);
    });
  });

  test('check in, then out; the counter waits for the check-in', () async {
    final s = SessionViewModel(r, clock: () => now);
    await s.signIn('cashier', '1234');
    final me = MyAttendanceViewModel(s);
    await me.load();
    expect(me.me!.name, 'Rahim Uddin');
    expect(me.mustCheckIn, isTrue);
    expect(await me.toggle(), isTrue);
    expect(me.checkedIn, isTrue);
    expect(me.mustCheckIn, isFalse);
    await me.checkOutIfIn();
    expect(me.checkedIn, isFalse);
    expect(me.data!.checkOut, now);
  });

  test('offline attendance never blocks the counter', () async {
    final s = SessionViewModel(r, clock: () => now);
    await s.signIn('cashier', '1234');
    db.offline = true;
    final me = MyAttendanceViewModel(s);
    await me.load();
    expect(me.loaded, isTrue);
    expect(me.mustCheckIn, isFalse);
  });

  test('outlet phone: wrong PIN refused, right PIN toggles', () async {
    final vm = StaffCheckInViewModel(r, place: db.warehouses.first);
    await vm.load();
    expect(vm.data, hasLength(8));
    final rahim = vm.data!.firstWhere((x) => x.employee.name == 'Rahim Uddin');
    expect(await vm.checkInOut(rahim.employee, '9999'), 'wrong_pin');
    expect(await vm.checkInOut(rahim.employee, '1234'), isNull);
    expect(vm.data!.firstWhere((x) => x.employee.id == rahim.employee.id).today.checkIn, now);
  });

  test('today at the outlet adds up to all staff', () async {
    final vm = AttendanceViewModel(r, places: [db.warehouses.first], withUnplaced: false);
    await vm.load();
    final x = AttendanceTotals(vm.data!.map((p) => p.today));
    expect(x.counts.values.fold(0, (a, b) => a + b), 8);
    vm.setRange(AttendanceRange.week);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(vm.from, DateTime(2026, 12, 7));
  });

  test('employees: search, outlet filter, new PIN', () async {
    final vm = EmployeesViewModel(r, places: db.warehouses, withUnplaced: true);
    await vm.load();
    expect(vm.data!.people, hasLength(31));
    vm.setQuery('emp-0015');
    expect(vm.visible.single.name, 'Rahim Uddin');
    vm
      ..setQuery('')
      ..setPlace(2);
    expect(vm.visible, hasLength(7));

    final edit = EmployeeEditViewModel(r, vm.data!.people.firstWhere((e) => e.name == 'Sumon Khan'));
    edit.update(edit.employee.copyWith(warehouseId: 2));
    expect(await edit.save(newPin: '4321'), isTrue);
    await vm.load();
    expect(vm.at(2), hasLength(8));
    expect(() => r.staff.checkInOut(edit.employee.id, pin: '1234'), throwsA(anything));
  });

  group('users', () {
    AppUser user(String login) => db.users.firstWhere((u) => u.login == login);

    test('role matrix follows Schema.md §4', () {
      expect(user('cashier').can(AppFunction.refundOnly), isFalse);
      expect(user('cashier').can(AppFunction.reports), isFalse);
      expect(user('manager').can(AppFunction.refundOnly), isTrue);
      expect(user('manager').can(AppFunction.purchase), isFalse);
      expect(user('purchase').seesSalesReports, isFalse);
      expect(user('management').viewsPurchase, isTrue);
      expect(user('management').can(AppFunction.purchase), isFalse);
      expect(user('management').can(AppFunction.userAccess), isFalse);
      expect(user('admin').editsStaff, isTrue);
      expect(user('management').editsStaff, isFalse);
    });

    test('a switch never gives more than the role allows', () {
      final u = user('cashier').copyWith(access: AppFunction.values.toSet());
      expect(u.can(AppFunction.purchase), isFalse);
      expect(u.can(AppFunction.refundOnly), isTrue);
      expect(u.can(AppFunction.reports), isTrue);
      expect(u.tabs, contains(AppTab.reports));
    });

    test('add a user, change switches, block', () async {
      final vm = UserEditViewModel(r, me: user('admin'), places: db.warehouses);
      await vm.load();
      vm
        ..link(vm.data!.firstWhere((e) => e.name == 'Tania Islam'))
        ..setLogin('Tania')
        ..setPassword('longenough')
        ..toggle(AppFunction.refundOnly);
      expect(vm.outletIds, {1});
      expect(await vm.save(), isTrue);
      final s = SessionViewModel(r);
      await s.signIn('tania', 'longenough');
      expect(s.user!.can(AppFunction.refundOnly), isTrue);
      expect(s.outlet!.id, 1);
      expect(s.configIds, [1]);
      expect((await r.staff.employeeOfUser(s.user!.uid))!.name, 'Tania Islam');

      final edit = UserEditViewModel(r, me: user('admin'), places: db.warehouses, uid: s.user!.uid);
      await edit.load();
      expect(await edit.setBlocked(true), isTrue);
      final again = SessionViewModel(r);
      await again.signIn('tania', 'longenough');
      expect(again.errorCode, 'blocked');
    });

    test('login already used', () async {
      final vm = UserEditViewModel(r, me: user('admin'), places: db.warehouses);
      await vm.load();
      vm
        ..setName('X')
        ..setLogin('cashier')
        ..setPassword('longenough')
        ..toggleOutlet(1);
      expect(await vm.save(), isFalse);
      expect(vm.errorCode, 'login_taken');
    });

    test('nobody locks themself out; only an admin touches an admin', () async {
      final own = UserEditViewModel(r, me: user('admin'), places: db.warehouses, uid: 10);
      await own.load();
      own.toggle(AppFunction.userAccess);
      expect(own.functions, contains(AppFunction.userAccess));
      expect(await own.setBlocked(true), isFalse);

      final mgmt = user('management').copyWith(access: {AppFunction.userAccess});
      final other = UserEditViewModel(r, me: mgmt, places: db.warehouses, uid: 10);
      await other.load();
      expect(other.locked, isTrue);
      expect(await other.save(), isFalse);
      expect(other.roles, isNot(contains(Role.admin)));
    });
  });
}

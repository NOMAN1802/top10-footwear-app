import '../data/local/snapshot_store.dart';
import '../data/repositories.dart';
import '../data/repositories/access_repository.dart';
import '../models/staff.dart';
import '../models/stock.dart';
import '../models/user.dart';
import 'attendance_vms.dart';
import 'load_vm.dart';

/// App users by id, or nothing when this user may not read them.
Future<Map<int, AppUser>> _appUsers(Repositories repos) async {
  try {
    return {for (final u in await repos.access.users()) u.uid: u};
  } catch (e) {
    if (isOffline(e)) rethrow;
    return const {};
  }
}

class EmployeesData {
  const EmployeesData({required this.people, required this.presentToday, required this.users});
  final List<Employee> people;

  /// Employee ids that came today.
  final Set<int> presentToday;
  final Map<int, AppUser> users;
}

/// Staff tab (AppFlow J9): everyone in scope, by outlet.
class EmployeesViewModel extends LoadViewModel<EmployeesData> {
  EmployeesViewModel(this.repos, {required this.places, required this.withUnplaced});
  final Repositories repos;
  final List<Warehouse> places;
  final bool withUnplaced;
  String query = '';

  /// null = all.
  int? placeId;

  @override
  Future<EmployeesData> fetch() async {
    final people = await employeesAt(repos, places, withUnplaced: withUnplaced);
    final now = repos.now();
    final days = await attendanceDays(repos, people, now, now);
    return EmployeesData(
      people: people,
      presentToday: {for (final e in days.entries) if (e.value.single.came) e.key},
      users: await _appUsers(repos),
    );
  }

  List<Employee> at(int? warehouseId) =>
      (data?.people ?? const []).where((e) => e.warehouseId == warehouseId).toList();

  List<Employee> get visible {
    final q = query.trim().toLowerCase();
    return (data?.people ?? const <Employee>[])
        .where((e) => placeId == null || e.warehouseId == placeId)
        .where((e) =>
            q.isEmpty ||
            e.name.toLowerCase().contains(q) ||
            e.code.toLowerCase().contains(q) ||
            (e.phone?.contains(q) ?? false))
        .toList();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void setPlace(int? id) {
    placeId = id;
    notifyListeners();
  }
}

class EmployeeData {
  const EmployeeData({required this.employee, required this.month, this.user});
  final Employee employee;
  final AttendanceTotals month;

  /// The app login, when linked and readable.
  final AppUser? user;
}

class EmployeeViewModel extends LoadViewModel<EmployeeData> {
  EmployeeViewModel(this.repos, {required this.employeeId});
  final Repositories repos;
  final int employeeId;

  @override
  Future<EmployeeData> fetch() async {
    final e = await repos.staff.employee(employeeId);
    if (e == null) throw StateError('employee $employeeId not found');
    final now = repos.now();
    final days = await attendanceDays(repos, [e], DateTime(now.year, now.month), now);
    return EmployeeData(
      employee: e,
      month: AttendanceTotals(days[e.id]!),
      user: e.userId == null ? null : (await _appUsers(repos))[e.userId],
    );
  }
}

class EmployeeEditData {
  const EmployeeEditData({required this.jobs, required this.schedules, required this.people});
  final List<JobPosition> jobs;
  final List<WorkSchedule> schedules;
  final List<Employee> people;
}

/// Edit employee, admin only.
class EmployeeEditViewModel extends LoadViewModel<EmployeeEditData> {
  EmployeeEditViewModel(this.repos, this.employee);
  final Repositories repos;
  Employee employee;
  bool busy = false;

  @override
  Future<EmployeeEditData> fetch() async => EmployeeEditData(
        jobs: await repos.staff.jobs(),
        schedules: await repos.staff.schedules(),
        people: (await repos.staff.employees()).where((e) => e.id != employee.id).toList(),
      );

  void update(Employee e) {
    employee = e;
    notifyListeners();
  }

  Future<bool> save({String? newPin}) async {
    busy = true;
    notifyListeners();
    try {
      await repos.staff.saveEmployee(employee, newPin: newPin);
      return true;
    } catch (_) {
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

/// Users tab (AppFlow J10).
class UsersViewModel extends LoadViewModel<List<AppUser>> {
  UsersViewModel(this.repos);
  final Repositories repos;
  Role? role;

  @override
  Future<List<AppUser>> fetch() async =>
      await repos.access.users()..sort((a, b) => a.name.compareTo(b.name));

  int count(Role r) => (data ?? const []).where((u) => u.role == r).length;
  List<AppUser> get visible =>
      (data ?? const <AppUser>[]).where((u) => role == null || u.role == role).toList();

  void setRole(Role? r) {
    role = r;
    notifyListeners();
  }
}

/// Add user / edit access. [me] is the signed-in user: nobody can lock
/// themself out, and only an admin can make or change an admin.
class UserEditViewModel extends LoadViewModel<List<Employee>> {
  UserEditViewModel(this.repos, {required this.me, required this.places, this.uid});
  final Repositories repos;
  final AppUser me;
  final int? uid;

  /// Outlets [me] may hand out.
  final List<Warehouse> places;

  AppUser? original;
  String name = '';
  String login = '';
  String password = '';
  Role role = Role.cashier;
  Set<int> outletIds = {};
  Set<AppFunction> functions = defaultAccess(Role.cashier);
  Employee? employee;
  bool busy = false;

  /// `login_taken`, `addon_missing`, `not_allowed`, `odoo`.
  String? errorCode;

  bool get isNew => uid == null;
  bool get isSelf => uid == me.uid;
  bool get _meAdmin => me.roles.contains(Role.admin);

  /// Someone given "Users and access" can't touch an admin.
  bool get locked => original?.role == Role.admin && !_meAdmin;
  List<Role> get roles => [for (final r in Role.values) if (r != Role.admin || _meAdmin) r];

  /// Employees without a login yet, to link a new user to.
  @override
  Future<List<Employee>> fetch() async {
    if (uid != null) {
      final u = (await repos.access.users()).firstWhere((x) => x.uid == uid);
      original = u;
      name = u.name;
      login = u.login;
      role = u.role;
      outletIds = {...u.allowedWarehouseIds};
      functions = u.functions;
      return const [];
    }
    return (await repos.staff.employees()).where((e) => e.userId == null).toList();
  }

  void setName(String v) => name = v.trim();
  void setPassword(String v) => password = v;
  void setLogin(String v) {
    login = v.trim().toLowerCase();
    if (errorCode != null) {
      errorCode = null;
      notifyListeners();
    }
  }

  /// A role gives its starting switches.
  void setRole(Role r) {
    role = r;
    functions = defaultAccess(r);
    if (isNew && (r == Role.management || r == Role.admin || r == Role.purchaseOfficer)) {
      outletIds = {for (final w in places) w.id};
    }
    notifyListeners();
  }

  void toggleOutlet(int id) {
    outletIds.contains(id) ? outletIds.remove(id) : outletIds.add(id);
    notifyListeners();
  }

  void link(Employee? e) {
    employee = e;
    if (e != null) {
      name = e.name;
      if (e.warehouseId != null && outletIds.isEmpty) outletIds = {e.warehouseId!};
    }
    notifyListeners();
  }

  /// The switch that lets you open this screen stays on for yourself.
  bool canSwitch(AppFunction f) => !(isSelf && f == AppFunction.userAccess);

  void toggle(AppFunction f) {
    if (!canSwitch(f)) return;
    functions = functions.contains(f) ? ({...functions}..remove(f)) : {...functions, f};
    notifyListeners();
  }

  Future<bool> save() async {
    if (locked) return false;
    final defaults = defaultAccess(role);
    final same = functions.length == defaults.length && functions.containsAll(defaults);
    return _run(() => repos.access.save(
          AppUser(
            uid: uid ?? 0,
            name: name,
            login: login,
            roles: {role},
            allowedConfigIds: original?.allowedConfigIds ?? const [],
            allowedWarehouseIds: outletIds.toList()..sort(),
            access: same ? null : functions,
            active: original?.active ?? true,
          ),
          password: isNew ? password : null,
          employeeId: employee?.id,
        ));
  }

  Future<bool> setBlocked(bool blocked) async {
    if (locked || isSelf || isNew) return false;
    return _run(() => repos.access.setBlocked(uid!, blocked));
  }

  Future<bool> _run(Future<AppUser> Function() step) async {
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      original = await step();
      return true;
    } on AccessException catch (e) {
      errorCode = e.code;
      return false;
    } catch (_) {
      errorCode = 'network';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}

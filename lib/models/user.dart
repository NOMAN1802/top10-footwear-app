/// Signed-in user, roles and functions (Schema.md §3–4).
library;

enum Role { cashier, outletManager, purchaseOfficer, management, admin }

/// Bottom-nav tabs (AppFlow.md).
enum AppTab { home, sales, stock, purchase, reports, staff, users }

/// The switches on "Users & access" (Schema.md §4 "Default access by role").
enum AppFunction {
  sell,
  exchangeReturn,
  refundOnly,
  closeDay,
  viewStock,
  receiveGoods,
  purchase,
  reports,
  othersAttendance,
  employeeDetails,
  userAccess,
}

/// What a role gives: on by default, can be turned on, or never.
enum AccessRule { on, optional, never }

/// Schema.md §4 "Default access by role". Own attendance is always on, so it
/// has no switch. Management's read-only view of purchases is not a switch
/// either: see [AppUser.viewsPurchase].
AccessRule accessRule(Role role, AppFunction f) {
  const on = <Role, Set<AppFunction>>{
    Role.cashier: {
      AppFunction.sell, AppFunction.exchangeReturn, AppFunction.closeDay, AppFunction.viewStock,
    },
    Role.outletManager: {
      AppFunction.sell, AppFunction.exchangeReturn, AppFunction.refundOnly, AppFunction.closeDay,
      AppFunction.viewStock, AppFunction.receiveGoods, AppFunction.reports,
      AppFunction.othersAttendance, AppFunction.employeeDetails,
    },
    Role.purchaseOfficer: {
      AppFunction.viewStock, AppFunction.receiveGoods, AppFunction.purchase, AppFunction.reports,
    },
    Role.management: {
      AppFunction.viewStock, AppFunction.reports, AppFunction.othersAttendance,
      AppFunction.employeeDetails,
    },
    Role.admin: {
      AppFunction.reports, AppFunction.othersAttendance, AppFunction.employeeDetails,
      AppFunction.userAccess,
    },
  };
  const optional = <Role, Set<AppFunction>>{
    Role.cashier: {AppFunction.refundOnly, AppFunction.reports},
    Role.management: {AppFunction.userAccess},
    Role.admin: {AppFunction.viewStock},
  };
  if (on[role]!.contains(f)) return AccessRule.on;
  return (optional[role]?.contains(f) ?? false) ? AccessRule.optional : AccessRule.never;
}

Set<AppFunction> defaultAccess(Role role) =>
    {for (final f in AppFunction.values) if (accessRule(role, f) == AccessRule.on) f};

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.login,
    required this.roles,
    required this.allowedConfigIds,
    required this.allowedWarehouseIds,
    this.access,
    this.active = true,
  });

  /// `res.users.id`; 0 for a user not saved yet.
  final int uid;
  final String name;
  final String login;
  final Set<Role> roles;
  final List<int> allowedConfigIds;
  final List<int> allowedWarehouseIds;

  /// Functions switched on for this user; null = the role's defaults.
  final Set<AppFunction>? access;

  /// False = blocked (`res.users.active`): cannot sign in.
  final bool active;

  /// The role shown on badges. Odoo can give a person more than one.
  Role get role => Role.values.lastWhere(roles.contains, orElse: () => Role.cashier);

  /// Whether this user may use [f]. A switch never gives more than the
  /// role allows. Odoo still enforces access; this only hides and blocks.
  bool can(AppFunction f) => roles.any((r) => switch (accessRule(r, f)) {
        AccessRule.never => false,
        AccessRule.on => access?.contains(f) ?? true,
        AccessRule.optional => access?.contains(f) ?? false,
      });

  Set<AppFunction> get functions => {for (final f in AppFunction.values) if (can(f)) f};

  bool get sells => can(AppFunction.sell);

  /// RFQ, PO and bill: officers work on them, management only looks.
  bool get viewsPurchase => can(AppFunction.purchase) || roles.contains(Role.management);

  /// Employee details are changed by the admin only.
  bool get editsStaff => roles.contains(Role.admin) && can(AppFunction.employeeDetails);

  /// Works across the outlets in [allowedWarehouseIds], not just one.
  bool get wide =>
      roles.contains(Role.management) ||
      roles.contains(Role.purchaseOfficer) ||
      roles.contains(Role.admin);

  /// A purchase officer's reports are purchases and stock, without sales.
  bool get seesSalesReports => can(AppFunction.reports) && roles.any((r) => r != Role.purchaseOfficer);

  /// Home belongs to the people at a counter.
  bool get _atCounter => roles.contains(Role.cashier) || roles.contains(Role.outletManager);

  /// Tabs this user may see, in order (Schema.md §4 "Bottom-nav by role").
  List<AppTab> get tabs {
    final seesStaff = !_atCounter &&
        (can(AppFunction.othersAttendance) || can(AppFunction.employeeDetails));
    final t = {
      if (_atCounter) AppTab.home,
      if (_atCounter && (can(AppFunction.sell) || can(AppFunction.exchangeReturn))) AppTab.sales,
      if (can(AppFunction.viewStock)) AppTab.stock,
      if (can(AppFunction.purchase) || can(AppFunction.receiveGoods)) AppTab.purchase,
      if (can(AppFunction.reports)) AppTab.reports,
      if (seesStaff) AppTab.staff,
      if (can(AppFunction.userAccess)) AppTab.users,
    };
    final order = roles.contains(Role.admin)
        ? const [AppTab.staff, AppTab.users, AppTab.reports, AppTab.home, AppTab.sales, AppTab.stock, AppTab.purchase]
        : AppTab.values;
    // Someone with every switch off still needs a place to check in.
    if (t.isEmpty) return const [AppTab.home];
    return order.where(t.contains).toList();
  }

  AppUser copyWith({
    int? uid,
    String? name,
    String? login,
    Set<Role>? roles,
    List<int>? allowedConfigIds,
    List<int>? allowedWarehouseIds,
    Set<AppFunction>? access,
    bool? active,
  }) =>
      AppUser(
        uid: uid ?? this.uid,
        name: name ?? this.name,
        login: login ?? this.login,
        roles: roles ?? this.roles,
        allowedConfigIds: allowedConfigIds ?? this.allowedConfigIds,
        allowedWarehouseIds: allowedWarehouseIds ?? this.allowedWarehouseIds,
        access: access ?? this.access,
        active: active ?? this.active,
      );
}

/// Signed-in user and roles (Schema.md §3–4).
library;

enum Role { cashier, outletManager, purchaseOfficer, management }

/// Bottom-nav tabs (AppFlow.md).
enum AppTab { home, sales, stock, purchase, reports }

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.login,
    required this.roles,
    required this.allowedConfigIds,
    required this.allowedWarehouseIds,
  });

  /// `res.users.id`
  final int uid;
  final String name;
  final String login;
  final Set<Role> roles;
  final List<int> allowedConfigIds;
  final List<int> allowedWarehouseIds;

  /// Tabs this user may see (Schema.md §4 "Bottom-nav by role").
  /// Odoo still enforces access; hiding is only for clarity.
  List<AppTab> get tabs {
    final t = <AppTab>{};
    for (final r in roles) {
      t.addAll(switch (r) {
        Role.cashier => [AppTab.home, AppTab.sales, AppTab.stock],
        Role.outletManager => AppTab.values,
        Role.purchaseOfficer => [AppTab.stock, AppTab.purchase, AppTab.reports],
        Role.management => [AppTab.stock, AppTab.reports],
      });
    }
    return AppTab.values.where(t.contains).toList();
  }

  bool get sells => roles.contains(Role.cashier) || roles.contains(Role.outletManager);
}

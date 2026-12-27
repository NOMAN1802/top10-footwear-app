import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/attendance/attendance_screen.dart';
import '../features/attendance/person_month_screen.dart';
import '../features/attendance/staff_check_in_screen.dart';
import '../features/auth/server_settings_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/close_day/close_day_screen.dart';
import '../features/payment/payment_screen.dart';
import '../features/receipt/receipt_screen.dart';
import '../features/sell/sell_screen.dart';
import '../features/home/home_screen.dart';
import '../features/purchase/po_screen.dart';
import '../features/purchase/purchase_screen.dart';
import '../features/purchase/receive_screen.dart';
import '../features/reports/generate_report_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/sales/sales_screen.dart';
import '../features/stock/stock_screen.dart';
import '../features/staff/employee_screen.dart';
import '../features/staff/employees_screen.dart';
import '../features/stock/style_detail_screen.dart';
import '../features/users/user_edit_screen.dart';
import '../features/users/users_screen.dart';
import '../models/user.dart';
import '../state/session_vm.dart';
import '../state/tab_vms.dart';
import '../widgets/bottom_nav.dart';

String tabPath(AppTab t) => '/${t.name}';

/// Whether [u] may open a screen outside the tab shell (Schema.md §4). Own
/// attendance is open to everyone.
bool _allowed(AppUser u, String loc) {
  bool any(List<AppFunction> fs) => fs.any(u.can);
  if (loc.startsWith('/close-day')) return u.can(AppFunction.closeDay);
  if (['/sell', '/payment', '/receipt', '/bill/'].any(loc.startsWith)) {
    return any([AppFunction.sell, AppFunction.exchangeReturn]);
  }
  if (loc == '/po/new') return u.can(AppFunction.purchase);
  if (loc.startsWith('/po/') && loc.endsWith('/receive')) {
    return any([AppFunction.purchase, AppFunction.receiveGoods]);
  }
  if (loc.startsWith('/po/')) return u.viewsPurchase || u.can(AppFunction.receiveGoods);
  if (loc == '/purchase-orders') return u.viewsPurchase;
  if (loc.startsWith('/style/')) return u.can(AppFunction.viewStock);
  if (loc == '/generate-report') return u.can(AppFunction.reports);
  if (loc == '/staff-check-in') return u.tabs.contains(AppTab.home);
  if (loc == '/attendance' || loc.startsWith('/attendance/')) {
    return u.can(AppFunction.othersAttendance);
  }
  if (loc == '/employees' || loc.startsWith('/employee/')) {
    return u.can(AppFunction.employeeDetails);
  }
  if (loc.startsWith('/user/')) return u.can(AppFunction.userAccess);
  return loc == '/my-attendance';
}

/// Routes with role-based redirects (TRD.md §2 go_router, Schema.md §4).
GoRouter buildRouter(SessionViewModel session) => GoRouter(
      initialLocation: '/sign-in',
      refreshListenable: session,
      redirect: (context, state) {
        final loc = state.matchedLocation;
        if (!session.signedIn) {
          return loc == '/sign-in' || loc == '/server-settings' ? null : '/sign-in';
        }
        final tabs = session.user!.tabs;
        final tab = AppTab.values.where((t) => tabPath(t) == loc).firstOrNull;
        final ok = tab != null ? tabs.contains(tab) : _allowed(session.user!, loc);
        return ok ? null : tabPath(tabs.first);
      },
      routes: [
        GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
        GoRoute(path: '/server-settings', builder: (_, _) => const ServerSettingsScreen()),
        GoRoute(
          path: '/sell',
          builder: (_, st) => SellScreen(
              preselectVariantId: int.tryParse(st.uri.queryParameters['variant'] ?? '')),
        ),
        GoRoute(path: '/payment', builder: (_, _) => const PaymentScreen()),
        GoRoute(
          path: '/receipt',
          builder: (_, st) => ReceiptScreen(autoPrint: st.uri.queryParameters['print'] == '1'),
        ),
        GoRoute(
          path: '/bill/:uid',
          builder: (_, st) => ReceiptScreen(uid: st.pathParameters['uid']),
        ),
        GoRoute(path: '/close-day', builder: (_, _) => const CloseDayScreen()),
        GoRoute(path: '/po/new', builder: (_, _) => const PoScreen()),
        GoRoute(
          path: '/po/:id',
          builder: (_, st) => PoScreen(poId: int.parse(st.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/po/:id/receive',
          builder: (_, st) => ReceiveScreen(poId: int.parse(st.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/style/:id',
          builder: (_, st) => StyleDetailScreen(
            styleId: int.parse(st.pathParameters['id']!),
            variantId: int.tryParse(st.uri.queryParameters['variant'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/purchase-orders',
          builder: (c, _) => PurchaseScreen(onBack: c.pop),
        ),
        GoRoute(path: '/generate-report', builder: (_, _) => const GenerateReportScreen()),
        GoRoute(path: '/staff-check-in', builder: (_, _) => const StaffCheckInScreen()),
        GoRoute(path: '/attendance', builder: (_, _) => const AttendanceScreen()),
        GoRoute(
          path: '/attendance/:id',
          builder: (_, st) => PersonMonthScreen(employeeId: int.parse(st.pathParameters['id']!)),
        ),
        GoRoute(path: '/my-attendance', builder: (_, _) => const MyMonthScreen()),
        GoRoute(path: '/employees', builder: (c, _) => EmployeesScreen(onBack: c.pop)),
        GoRoute(
          path: '/employee/:id',
          builder: (_, st) => EmployeeScreen(employeeId: int.parse(st.pathParameters['id']!)),
        ),
        GoRoute(path: '/user/new', builder: (_, _) => const UserEditScreen()),
        GoRoute(
          path: '/user/:id',
          builder: (_, st) => UserEditScreen(uid: int.parse(st.pathParameters['id']!)),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => _Shell(shell: shell, session: session),
          branches: [
            for (final t in AppTab.values)
              StatefulShellBranch(routes: [
                GoRoute(
                  path: tabPath(t),
                  builder: (_, st) => switch (t) {
                    AppTab.home => const HomeScreen(),
                    AppTab.sales => const SalesScreen(),
                    AppTab.stock => const StockScreen(),
                    AppTab.purchase => PurchaseScreen(
                        key: ValueKey(st.uri.query),
                        initialFilter:
                            st.uri.queryParameters['filter'] == 'receive' ? PoFilter.toReceive : null,
                      ),
                    AppTab.reports => const ReportsScreen(),
                    AppTab.staff => const EmployeesScreen(),
                    AppTab.users => const UsersScreen(),
                  },
                ),
              ]),
          ],
        ),
      ],
    );

class _Shell extends StatelessWidget {
  const _Shell({required this.shell, required this.session});
  final StatefulNavigationShell shell;
  final SessionViewModel session;

  @override
  Widget build(BuildContext context) {
    final tabs = session.user?.tabs ?? const [];
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppBottomNav(
        tabs: tabs,
        current: AppTab.values[shell.currentIndex],
        onTap: (t) => shell.goBranch(t.index, initialLocation: t.index == shell.currentIndex),
      ),
    );
  }
}

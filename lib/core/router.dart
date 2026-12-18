import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
import '../features/reports/reports_screen.dart';
import '../features/sales/sales_screen.dart';
import '../features/stock/stock_screen.dart';
import '../features/stock/style_detail_screen.dart';
import '../models/user.dart';
import '../state/session_vm.dart';
import '../state/tab_vms.dart';
import '../widgets/bottom_nav.dart';

String tabPath(AppTab t) => '/${t.name}';

const _counterRoutes = ['/sell', '/payment', '/receipt', '/bill/', '/close-day'];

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
        // Counter screens (outside the tab shell) are for roles that sell.
        if (_counterRoutes.any(loc.startsWith)) {
          return session.user!.sells ? null : tabPath(tabs.first);
        }
        if (loc.startsWith('/po/')) {
          return tabs.contains(AppTab.purchase) ? null : tabPath(tabs.first);
        }
        if (loc.startsWith('/style/')) {
          return tabs.contains(AppTab.stock) ? null : tabPath(tabs.first);
        }
        final current = AppTab.values.where((t) => tabPath(t) == loc).firstOrNull;
        if (loc == '/sign-in' || current == null || !tabs.contains(current)) {
          return tabPath(tabs.first);
        }
        return null;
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

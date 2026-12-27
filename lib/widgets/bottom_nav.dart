import 'package:material_ui/material_ui.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/theme.dart';
import '../models/user.dart';

/// Bottom nav: 5 tabs max, 20 px icons, 11 px labels; active = brand text
/// + 2 px top bar (UISpec.md §5). Tabs a role can't use are not passed in.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.tabs, required this.current, required this.onTap});
  final List<AppTab> tabs;
  final AppTab current;
  final ValueChanged<AppTab> onTap;

  static IconData icon(AppTab t) => switch (t) {
        AppTab.home => Icons.home_outlined,
        AppTab.sales => Icons.receipt_long_outlined,
        AppTab.stock => Icons.inventory_2_outlined,
        AppTab.purchase => Icons.local_shipping_outlined,
        AppTab.reports => Icons.bar_chart_outlined,
        AppTab.staff => Icons.groups_outlined,
        AppTab.users => Icons.admin_panel_settings_outlined,
      };

  static String label(AppLocalizations t, AppTab tab) => switch (tab) {
        AppTab.home => t.navHome,
        AppTab.sales => t.navSales,
        AppTab.stock => t.navStock,
        AppTab.purchase => t.navPurchase,
        AppTab.reports => t.navReports,
        AppTab.staff => t.navStaff,
        AppTab.users => t.navUsers,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(children: [
          for (final tab in tabs)
            Expanded(
              child: Semantics(
                selected: tab == current,
                button: true,
                child: InkWell(
                  onTap: () => onTap(tab),
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          width: 2,
                          color: tab == current ? AppColors.brand : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(icon(tab),
                          size: 20,
                          color: tab == current ? AppColors.brand : AppColors.muted),
                      const SizedBox(height: 3),
                      Text(label(t, tab),
                          style: AppText.micro.copyWith(
                              color: tab == current ? AppColors.brand : AppColors.muted)),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

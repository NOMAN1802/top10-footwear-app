import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/theme.dart';
import '../state/pos_vm.dart';
import '../state/session_vm.dart';

/// Header menu: language, send waiting bills, demo offline switch (mock
/// data only), sign out.
class ShellMenu extends StatelessWidget {
  const ShellMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<SessionViewModel>();
    final pos = context.read<PosViewModel>();
    final mock = s.repos.mockDb;
    return PopupMenuButton<String>(
      tooltip: t.menu,
      icon: const Icon(Icons.more_vert, color: AppColors.ink),
      onSelected: (v) async {
        switch (v) {
          case 'lang':
            s.setLocale(Locale(s.bangla ? 'en' : 'bn'));
          case 'sync':
            final n = await s.repos.queue.flush();
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(t.syncedN(n))));
            }
          case 'offline':
            mock!.offline = !mock.offline;
            if (!mock.offline) await s.repos.queue.flush();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(mock.offline ? t.demoOfflineOn : t.demoOfflineOff)));
            }
          default:
            pos.reset();
            await s.signOut();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'lang', child: Text(s.bangla ? 'English' : 'বাংলা')),
        if (pos.pendingSync > 0)
          PopupMenuItem(value: 'sync', child: Text(t.sendWaiting(pos.pendingSync))),
        if (mock != null)
          CheckedPopupMenuItem(value: 'offline', checked: mock.offline, child: Text(t.demoOffline)),
        PopupMenuItem(value: 'out', child: Text(t.signOut)),
      ],
    );
  }
}

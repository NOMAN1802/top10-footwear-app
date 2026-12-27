import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import 'server_settings_screen.dart';

/// 01 Sign in (AppFlow J1). Phase 2 finishes the design; Phase 1 needs it
/// so each role's tabs can be opened.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  String _error(AppLocalizations t, String code) => switch (code) {
    'bad_credentials' => t.errBadCredentials,
    'blocked' => t.errBlocked,
    'no_outlet' => t.errNoOutlet,
    'expired' => t.errExpired,
    'timeout' => t.errTimeout,
    _ => t.errNetwork,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<SessionViewModel>();
    final pickOutlet = s.user != null && s.outlet == null;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.screen),
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.brand,
                    borderRadius: BorderRadius.circular(AppSpace.rButton),
                  ),
                  // Placeholder until the client supplies the logo.
                  child: Text(
                    '10',
                    style: AppText.section.copyWith(color: AppColors.surface),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(t.brandName, style: AppText.section)),
                LanguageToggle(
                  bangla: s.bangla,
                  onChanged: (bn) => s.setLocale(Locale(bn ? 'bn' : 'en')),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              pickOutlet ? t.pickOutlet : t.signInTitle,
              style: AppText.titleSignIn,
            ),
            const SizedBox(height: 4),
            Text(
              pickOutlet ? t.pickOutletHint : t.signInHint,
              style: AppText.meta,
            ),
            const SizedBox(height: 24),
            if (!pickOutlet) ...[
              TextField(
                controller: _login,
                decoration: InputDecoration(labelText: t.username),
                textInputAction: TextInputAction.next,
                autocorrect: false,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: _hide,
                decoration: InputDecoration(
                  labelText: t.password,
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _hide = !_hide),
                    icon: Icon(
                      _hide
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    tooltip: _hide ? t.showPassword : t.hidePassword,
                  ),
                ),
                onSubmitted: (_) => s.signIn(_login.text, _password.text),
              ),
              if (s.errorCode != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 16,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _error(t, s.errorCode!),
                        style: AppText.meta.copyWith(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: s.busy
                    ? null
                    : () => s.signIn(_login.text, _password.text),
                child: Text(s.busy ? t.signingIn : t.signIn),
              ),
              if (Env.dataSource == DataSource.mock) ...[
                const SizedBox(height: 24),
                AppCard(
                  title: t.demoUsers,
                  child: Text(t.demoUsersHint, style: AppText.meta),
                ),
              ],
              // Server settings only matter for the Odoo build; hidden in the demo.
              if (Env.dataSource == DataSource.odoo) ...[
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: () async {
                      final router = GoRouter.of(context);
                      if (await askAdminPin(context)) {
                        router.go('/server-settings');
                      }
                    },
                    icon: const Icon(Icons.dns_outlined, size: 18),
                    label: Text(t.serverSettings),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ] else ...[
              for (final w in s.outlets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    onPressed: s.busy ? null : () => s.pickOutlet(w),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(w.name),
                  ),
                ),
              TextButton(onPressed: s.signOut, child: Text(t.back)),
            ],
          ],
        ),
      ),
    );
  }
}

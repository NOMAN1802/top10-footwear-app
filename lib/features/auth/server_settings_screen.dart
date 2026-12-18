import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/server_settings_vm.dart';
import '../../state/session_vm.dart';
import '../../widgets/components.dart';
import '../../widgets/sheet.dart';

/// Asks for the admin PIN; true when it matches (Schema.md §3).
Future<bool> askAdminPin(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final pin = Env.adminPin;
  if (pin.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.settingsLocked)));
    return false;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _PinDialog(pin: pin),
  );
  return ok ?? false;
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({required this.pin});
  final String pin;
  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _c = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    if (_c.text == widget.pin) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _wrong = true);
      _c.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.adminPin, style: AppText.section),
      content: TextField(
        controller: _c,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 8,
        decoration: InputDecoration(
          labelText: t.adminPin,
          counterText: '',
          errorText: _wrong ? t.wrongPin : null,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.cancel)),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          child: Text(t.openAction),
        ),
      ],
    );
  }
}

/// 14 Server settings (AppFlow J8).
class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({super.key});
  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen> {
  late final ServerSettingsViewModel _vm =
      ServerSettingsViewModel(context.read<SessionViewModel>().repos)..load().then((_) => _fill());
  final _url = TextEditingController();
  final _db = TextEditingController();

  void _fill() {
    if (!mounted) return;
    _url.text = _vm.url;
    _db.text = _vm.db;
  }

  @override
  void dispose() {
    _vm.dispose();
    _url.dispose();
    _db.dispose();
    super.dispose();
  }

  String? _message(AppLocalizations t) => switch (_vm.result) {
        'ok' => t.connectedTo(_vm.version ?? ''),
        'not_https' => t.errNotHttps,
        'no_db' => t.errNoDb,
        'unreachable' => t.errUnreachable,
        _ => null,
      };

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    if (await _vm.save(_url.text, _db.text)) {
      messenger.showSnackBar(SnackBar(content: Text(t.serverSaved)));
      router.go('/sign-in');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final msg = _message(t);
        final ok = _vm.result == 'ok';
        return Scaffold(
          appBar: AppHeader(
            title: t.serverSettings,
            meta: t.serverSettingsHint,
            onBack: () => context.go('/sign-in'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpace.screen),
            children: [
              if (Env.dataSource == DataSource.mock) ...[
                AppCard(child: Text(t.demoServerNote, style: AppText.meta)),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _url,
                decoration: InputDecoration(
                    labelText: t.serverAddress, hintText: 'https://erp.example.com'),
                keyboardType: TextInputType.url,
                autocorrect: false,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _db,
                decoration: InputDecoration(labelText: t.databaseName),
                autocorrect: false,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _vm.busy ? null : () => _vm.test(_url.text, _db.text),
                child: Text(_vm.busy ? t.testing : t.testConnection),
              ),
              if (msg != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Row(children: [
                    Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
                        size: 16, color: ok ? AppColors.success : AppColors.danger),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(msg,
                          style: AppText.meta
                              .copyWith(color: ok ? AppColors.success : AppColors.danger)),
                    ),
                  ]),
                ),
              ],
            ],
          ),
          bottomNavigationBar: FooterBar(
            child: FilledButton(
              onPressed: _vm.busy || !_vm.loaded ? null : _save,
              child: Text(t.save),
            ),
          ),
        );
      },
    );
  }
}

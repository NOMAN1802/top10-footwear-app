import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/l10n/gen/app_localizations.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'data/printing/receipt_printer.dart';
import 'data/repositories.dart';
import 'state/attendance_vms.dart';
import 'state/pos_vm.dart';
import 'state/session_vm.dart';

class FootwearApp extends StatefulWidget {
  const FootwearApp({super.key, required this.repos, this.printer, this.watchConnectivity = true});
  final Repositories repos;
  final ReceiptPrinter? printer;

  /// Off in widget tests (no platform plugin there).
  final bool watchConnectivity;

  @override
  State<FootwearApp> createState() => _FootwearAppState();
}

class _FootwearAppState extends State<FootwearApp> with WidgetsBindingObserver {
  late final SessionViewModel _session = SessionViewModel(widget.repos);
  late final PosViewModel _pos = PosViewModel(_session);
  late final MyAttendanceViewModel _attendance = MyAttendanceViewModel(_session);
  late final ReceiptPrinter _printer = widget.printer ?? PdfReceiptPrinter();
  late final GoRouter _router = buildRouter(_session);
  StreamSubscription<List<ConnectivityResult>>? _net;
  Timer? _flushTimer;
  bool _wasSignedIn = false;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
    WidgetsBinding.instance.addObserver(this);
    widget.repos.odoo?.client.onSessionExpired = _session.expire;
    widget.repos.queue.refreshCount();
    if (widget.watchConnectivity) {
      // TRD.md §5: replay queued sales when the connection comes back,
      // and every minute in case the change was missed.
      try {
        _net = Connectivity().onConnectivityChanged.listen((r) {
          if (!r.contains(ConnectivityResult.none)) widget.repos.queue.flush();
        });
      } catch (_) {}
      _flushTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (widget.repos.queue.pendingCount > 0) widget.repos.queue.flush();
        _checkTimeout();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkTimeout();
  }

  /// 12-hour sign-out, but never with pairs in the cart: it waits for the
  /// sale to finish (next minute).
  void _checkTimeout() {
    if (_pos.cart.isEmpty) _session.enforceTimeout();
  }

  void _onSession() {
    final now = _session.signedIn;
    if (now && !_wasSignedIn) {
      _pos.loadCounter();
      _attendance.load();
    }
    if (!now && _wasSignedIn) {
      _pos.reset();
      _attendance.reset();
    }
    _wasSignedIn = now;
  }

  @override
  void dispose() {
    _net?.cancel();
    _flushTimer?.cancel();
    _session.removeListener(_onSession);
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _attendance.dispose();
    _pos.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: _session),
          ChangeNotifierProvider.value(value: _pos),
          ChangeNotifierProvider.value(value: _attendance),
          Provider<ReceiptPrinter>.value(value: _printer),
        ],
        child: Consumer<SessionViewModel>(
          builder: (_, s, _) => MaterialApp.router(
            onGenerateTitle: (c) => AppLocalizations.of(c).brandName,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            locale: s.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            routerConfig: _router,
          ),
        ),
      );
}

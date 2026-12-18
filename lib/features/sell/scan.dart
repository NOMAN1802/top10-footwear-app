import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../widgets/sheet.dart';

/// Returns a scanned or typed barcode, or null.
///
/// Phones open the camera (`mobile_scanner`, EAN-13 / Code-128 per TRD.md
/// §2) with "Type it instead" below. The web preview and any phone without
/// a camera go straight to typed entry; a USB / Bluetooth scanner that acts
/// as a keyboard works there and in the search boxes.
Future<String?> scanBarcode(BuildContext context, {bool camera = !kIsWeb}) async {
  if (camera) {
    final r = await Navigator.of(context).push<_ScanResult>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => const _CameraScan()),
    );
    if (r == null) return null;
    if (r.code != null) return r.code;
    if (!context.mounted) return null;
  }
  return _typeBarcode(context);
}

class _ScanResult {
  const _ScanResult(this.code);
  final String? code; // null = "type it instead"
}

Future<String?> _typeBarcode(BuildContext context) {
  final t = AppLocalizations.of(context);
  final ctrl = TextEditingController();
  return showAppSheet<String>(
    context,
    title: t.scanBarcode,
    builder: (ctx) => TextField(
      controller: ctrl,
      autofocus: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: t.barcode, hintText: '2000000010010'),
      onSubmitted: (v) => Navigator.pop(ctx, v.trim().isEmpty ? null : v.trim()),
    ),
    action: (ctx) => FilledButton(
      onPressed: () => Navigator.pop(ctx, ctrl.text.trim().isEmpty ? null : ctrl.text.trim()),
      child: Text(t.find),
    ),
  );
}

class _CameraScan extends StatefulWidget {
  const _CameraScan();
  @override
  State<_CameraScan> createState() => _CameraScanState();
}

class _CameraScanState extends State<_CameraScan> {
  final _ctrl = MobileScannerController(
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.code128],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture c) {
    final code = c.barcodes.map((b) => b.rawValue).nonNulls.firstOrNull;
    if (_done || code == null || code.isEmpty) return;
    _done = true;
    HapticFeedback.mediumImpact();
    Navigator.pop(context, _ScanResult(code));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(t.scanBarcode),
        actions: [
          IconButton(
            tooltip: t.torch,
            onPressed: _ctrl.toggleTorch,
            icon: const Icon(Icons.flashlight_on_outlined),
          ),
        ],
      ),
      body: Stack(children: [
        MobileScanner(
          controller: _ctrl,
          onDetect: _onDetect,
          errorBuilder: (ctx, e) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(t.cameraUnavailable,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: Colors.white)),
            ),
          ),
        ),
        // Aim box sized for a shoe-box label.
        Center(
          child: Container(
            width: 260,
            height: 140,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(AppSpace.rCard),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
          child: Column(children: [
            Text(t.scanHint,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: Colors.white)),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => Navigator.pop(context, const _ScanResult(null)),
              child: Text(t.typeBarcodeInstead),
            ),
          ]),
        ),
      ]),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/theme.dart';

/// Search box + dark scan button (Sell.dc.html, Stock.dc.html).
class SearchScanBar extends StatelessWidget {
  const SearchScanBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onScan,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(children: [
        Expanded(
          child: SizedBox(
            height: 42,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: t.searchStylesHint,
                prefixIcon: const Icon(Icons.search, size: 16, color: AppColors.muted),
                fillColor: AppColors.bg,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 44,
          height: 42,
          child: Tooltip(
            message: t.scanBarcode,
            child: Material(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(AppSpace.rButton),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpace.rButton),
                onTap: onScan,
                child: const Icon(Icons.qr_code_scanner, color: AppColors.surface, size: 20),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// A full EAN-8 / EAN-13 / Code-128 number typed or sent by a keyboard scanner.
bool looksLikeBarcode(String s) => RegExp(r'^\d{8,14}$').hasMatch(s.trim());

import 'package:material_ui/material_ui.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/theme.dart';
import '../models/stock.dart';
import 'components.dart';
import 'sheet.dart';

/// Header button that opens the outlet list. [picked] null = all outlets;
/// set [allowAll] false where one outlet is always chosen.
class OutletButton extends StatelessWidget {
  const OutletButton({
    super.key,
    required this.places,
    required this.picked,
    required this.title,
    required this.onPick,
    this.allowAll = true,
  });
  final List<Warehouse> places;
  final Warehouse? picked;
  final String title;
  final ValueChanged<Warehouse?> onPick;
  final bool allowAll;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return OutlinedButton(
      onPressed: () async {
        final r = await pickOutletSheet(context, title: title, places: places, allowAll: allowAll);
        if (r != null) onPick(r.$1);
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(picked?.code ?? t.allOutlets, style: AppText.bodyStrong),
        const Icon(Icons.arrow_drop_down, size: 18),
      ]),
    );
  }
}

/// Null = closed without choosing; `(null,)` = all outlets.
Future<(Warehouse?,)?> pickOutletSheet(BuildContext context,
        {required String title, required List<Warehouse> places, bool allowAll = true}) =>
    showAppSheet<(Warehouse?,)>(
      context,
      title: title,
      builder: (ctx) => Column(children: [
        if (allowAll)
          ListRow(
              title: AppLocalizations.of(ctx).allOutlets,
              inset: 0,
              onTap: () => Navigator.pop(ctx, (null,))),
        for (final w in places)
          ListRow(title: w.name, inset: 0, onTap: () => Navigator.pop(ctx, (w,))),
      ]),
    );

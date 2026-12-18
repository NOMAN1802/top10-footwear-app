import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/gen/app_localizations.dart';
import '../../core/theme.dart';
import '../../state/pos_vm.dart';
import '../../widgets/sheet.dart';

/// J1 step 3–4: opening cash before the first sale of the day.
Future<bool?> showOpeningCashSheet(BuildContext context) {
  final pos = context.read<PosViewModel>();
  final t = AppLocalizations.of(context);
  final ctrl = TextEditingController(text: '5000');
  return showAppSheet<bool>(
    context,
    title: t.openCounterTitle,
    builder: (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(t.openCounterHint, style: AppText.meta),
      const SizedBox(height: 12),
      TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        decoration: InputDecoration(labelText: t.openingCash, prefixText: '৳ '),
        style: AppText.amountL,
      ),
    ]),
    action: (ctx) => FilledButton(
      onPressed: () async {
        final v = double.tryParse(ctrl.text) ?? 0;
        await pos.openCounter(v);
        if (ctx.mounted) Navigator.pop(ctx, true);
      },
      child: Text(t.openCounter),
    ),
  );
}

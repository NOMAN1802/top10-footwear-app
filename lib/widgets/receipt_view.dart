import 'package:material_ui/material_ui.dart';

import '../core/receipt.dart';
import '../core/theme.dart';

/// On-screen receipt preview in IBM Plex Mono (UISpec.md §3 Receipt).
class ReceiptView extends StatelessWidget {
  const ReceiptView({super.key, required this.lines});
  final List<ReceiptLine> lines;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final l in lines)
            if (l.rule)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: _Dashes(),
              )
            else if (l.right.isEmpty)
              Text(l.left,
                  textAlign: l.center ? TextAlign.center : TextAlign.left,
                  style: l.bold ? AppText.receiptTotal : AppText.receipt)
            else
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: Text(l.left, style: l.bold ? AppText.receiptTotal : AppText.receipt)),
                const SizedBox(width: 8),
                Text(l.right, style: l.bold ? AppText.receiptTotal : AppText.receipt),
              ]),
        ]),
      );
}

class _Dashes extends StatelessWidget {
  const _Dashes();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, b) => Row(
          children: [
            for (var i = 0; i < (b.maxWidth / 6).floor(); i++)
              Container(width: 3, height: 1, margin: const EdgeInsets.only(right: 3), color: AppColors.disabled),
          ],
        ),
      );
}

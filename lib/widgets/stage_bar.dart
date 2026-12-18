import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Purchase stage bar (UISpec.md): 4 segments, 4 px bars, done / current =
/// `brand`, upcoming = `line`; labels under each bar.
class StageBar extends StatelessWidget {
  const StageBar({super.key, required this.labels, required this.current});
  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Row(children: [
          for (final (i, l) in labels.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.brand : AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 4),
                Text(l,
                    style: AppText.micro.copyWith(
                        color: i == current ? AppColors.ink : AppColors.muted,
                        fontWeight: i == current ? FontWeight.w600 : FontWeight.w500)),
              ]),
            ),
          ],
        ]),
      );
}

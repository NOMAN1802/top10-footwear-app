import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'components.dart';
import 'sheet.dart';

/// Read-only value under its label, for detail cards.
class LabelValue extends StatelessWidget {
  const LabelValue(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppText.meta),
          const SizedBox(height: 1),
          Text(value, style: AppText.body),
        ]),
      );
}

/// Looks like a text field, opens a sheet to choose from.
class PickField extends StatelessWidget {
  const PickField({super.key, required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpace.rButton),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: onTap == null ? null : const Icon(Icons.arrow_drop_down, size: 20),
            ),
            child: Text(value, style: AppText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      );
}

/// Sheet with one row per item; null when closed without choosing.
Future<T?> pickFromList<T extends Object>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) label,
  String? Function(T)? meta,
}) =>
    showAppSheet<T>(
      context,
      title: title,
      builder: (ctx) => Column(children: [
        for (final x in items)
          ListRow(
              title: label(x),
              meta: meta?.call(x),
              inset: 0,
              onTap: () => Navigator.pop(ctx, x)),
      ]),
    );

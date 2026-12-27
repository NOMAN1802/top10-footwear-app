import 'package:material_ui/material_ui.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../core/format.dart';
import '../data/local/snapshot_store.dart';
import '../core/theme.dart';

/// Shared components, fixed by UISpec.md §5.

/// Header: surface, bottom border, title 18/600 + meta line.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key, required this.title, this.meta, this.action, this.onBack});
  final String title;
  final String? meta;
  final Widget? action;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        padding: EdgeInsets.fromLTRB(
            onBack == null ? 16 : 4, MediaQuery.paddingOf(context).top + 14, 16, 12),
        child: Row(children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, size: 22, color: AppColors.ink),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (meta != null)
                Text(meta!, style: AppText.meta, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          ?action,
        ]),
      );
}

/// Card: surface, 1 px line, radius 10, padding 14, optional heading row.
class AppCard extends StatelessWidget {
  const AppCard({super.key, this.title, this.trailing, required this.child, this.padding});
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(AppSpace.rCard),
        ),
        padding: padding ?? const EdgeInsets.all(AppSpace.cardPad),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (title != null) ...[
            Row(children: [
              Expanded(child: Text(title!, style: AppText.section)),
              ?trailing,
            ]),
            const SizedBox(height: 10),
          ],
          child,
        ]),
      );
}

enum BadgeTone { brand, info, success, warning, danger, neutral }

/// Badge: 11/600, radius 4, padding 2/8, tint background + dark text.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.neutral});
  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      BadgeTone.brand => (AppColors.brandTint, AppColors.brandDark),
      BadgeTone.info => (AppColors.infoTint, AppColors.info),
      BadgeTone.success => (const Color(0x1A15803D), AppColors.success),
      BadgeTone.warning => (AppColors.warningTint, AppColors.warning),
      BadgeTone.danger => (AppColors.dangerTint, AppColors.danger),
      BadgeTone.neutral => (AppColors.lineSoft, AppColors.ink2),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppSpace.rBadge)),
      child: Text(label, style: AppText.badge.copyWith(color: fg)),
    );
  }
}

/// Chip row: 36 px pills, horizontal scroll, never wraps.
class ChipBar extends StatelessWidget {
  const ChipBar({super.key, required this.labels, required this.selected, required this.onTap});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen, vertical: 4),
          itemCount: labels.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final on = i == selected;
            return Semantics(
              selected: on,
              button: true,
              child: GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? AppColors.ink : AppColors.surface,
                    border: Border.all(color: on ? AppColors.ink : AppColors.field),
                    borderRadius: BorderRadius.circular(AppSpace.rChip),
                  ),
                  child: Text(labels[i],
                      style: on
                          ? AppText.bodyStrong.copyWith(color: AppColors.surface, fontSize: 13)
                          : AppText.body.copyWith(fontSize: 13)),
                ),
              ),
            );
          },
        ),
      );
}

/// List row: min 56 px, 10/16 padding, title 14/600, meta 12, amount right.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.meta,
    this.amount,
    this.amountColor,
    this.badges = const [],
    this.onTap,
    this.divider = true,
    this.inset = 16,
  });
  final String title;
  final String? meta;
  final String? amount;
  final Color? amountColor;
  final List<Widget> badges;
  final VoidCallback? onTap;
  final bool divider;

  /// Horizontal padding: 16 on a screen, 0 inside a card.
  final double inset;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: EdgeInsets.symmetric(horizontal: inset, vertical: 10),
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: AppColors.lineSoft))
                : null,
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppText.bodyStrong),
                if (meta != null) Text(meta!, style: AppText.meta),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(spacing: 6, runSpacing: 4, children: badges),
                ],
              ]),
            ),
            if (amount != null)
              Text(amount!,
                  textAlign: TextAlign.right,
                  style: AppText.bodyStrong.copyWith(color: amountColor)),
            if (onTap != null)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.chevron_right, size: 16, color: AppColors.disabled),
              ),
          ]),
        ),
      );
}

/// Label above a figure (KPI tile).
class Kpi extends StatelessWidget {
  const Kpi({super.key, required this.label, required this.value, this.large = false});
  final String label;
  final String value;
  final bool large;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.meta),
          const SizedBox(height: 2),
          Text(value,
              style: large ? AppText.display : AppText.bodyStrong.copyWith(fontSize: 17)),
        ],
      );
}

/// Loading / error / empty wrapper for screens backed by a view-model.
class LoadState extends StatelessWidget {
  const LoadState({
    super.key,
    required this.loading,
    required this.error,
    required this.hasData,
    required this.onRetry,
    required this.builder,
    this.staleAt,
  });

  /// Set when the data shown is a saved copy (offline); adds [StaleBanner].
  final DateTime? staleAt;
  final bool loading;
  final Object? error;
  final bool hasData;
  final VoidCallback onRetry;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (!hasData && loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.brand));
    }
    if (!hasData && error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(t.loadFailed, style: AppText.section, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(isOffline(error!) ? t.errOfflineNoCopy : '$error',
                style: AppText.meta, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(t.retry)),
          ]),
        ),
      );
    }
    if (staleAt == null) return builder(context);
    return Column(children: [
      StaleBanner(savedAt: staleAt!),
      Expanded(child: Builder(builder: builder)),
    ]);
  }
}

/// "Offline · last updated 14:05" (TRD.md §5 Offline).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, this.now});
  final DateTime savedAt;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final n = now ?? DateTime.now();
    final sameDay = n.year == savedAt.year && n.month == savedAt.month && n.day == savedAt.day;
    final when = sameDay ? Fmt.time(savedAt) : '${Fmt.dayMonth(savedAt)} ${Fmt.time(savedAt)}';
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: AppColors.warningTint,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          const Icon(Icons.cloud_off_outlined, size: 16, color: AppColors.warning),
          const SizedBox(width: 8),
          Expanded(
            child: Text(t.offlineLastUpdated(when),
                style: AppText.meta.copyWith(color: AppColors.warning, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
    );
  }
}

/// EN / বাংলা toggle (AppFlow J1 step 1).
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, required this.bangla, required this.onChanged});
  final bool bangla;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool on, bool value) => Semantics(
          selected: on,
          button: true,
          child: GestureDetector(
            onTap: () => onChanged(value),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.ink : AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpace.rChip),
              ),
              child: Text(label,
                  style: AppText.micro.copyWith(
                      color: on ? AppColors.surface : AppColors.ink, fontSize: 12)),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.field),
        borderRadius: BorderRadius.circular(AppSpace.rChip),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        seg('EN', !bangla, false),
        seg('বাংলা', bangla, true),
      ]),
    );
  }
}

/// Numbered heading for the steps of a form; a tick once the part is done.
class StepTitle extends StatelessWidget {
  const StepTitle(this.number, this.text, {super.key, required this.done});
  final int number;
  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
        child: Row(children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done ? AppColors.success : AppColors.brand,
              borderRadius: BorderRadius.circular(AppSpace.rButton),
            ),
            child: done
                ? Icon(Icons.check,
                    size: 16,
                    color: AppColors.surface,
                    semanticLabel: AppLocalizations.of(context).stepDone)
                : Text('$number',
                    style: AppText.bodyStrong.copyWith(fontSize: 13, color: AppColors.surface)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppText.section)),
        ]),
      );
}

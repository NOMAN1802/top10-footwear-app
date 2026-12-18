import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:top10_footwear/core/l10n/gen/app_localizations.dart';
import 'package:top10_footwear/core/theme.dart';
import 'package:top10_footwear/widgets/components.dart';
import 'package:top10_footwear/widgets/stage_bar.dart';

/// Golden tests for the fixed components (TRD.md §5 quality gates,
/// UISpec.md §5). Update with `flutter test --update-goldens test/goldens_test.dart`
/// after an intended design change.
Widget host(Widget child, {String lang = 'en'}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      home: Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: RepaintBoundary(child: SizedBox(width: 390, child: child))),
      ),
    );

Future<void> golden(WidgetTester t, String name, Widget w, {String lang = 'en'}) async {
  await t.binding.setSurfaceSize(const Size(390, 400));
  t.view.devicePixelRatio = 2;
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(host(w, lang: lang));
  await t.pumpAndSettle();
  await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('goldens/$name.png'));
}

void main() {
  final saved = DateTime(2026, 12, 7, 14, 5);
  final today = DateTime(2026, 12, 7, 18);

  testWidgets('offline strip', (t) async {
    await golden(
        t,
        'offline_strip',
        Column(mainAxisSize: MainAxisSize.min, children: [
          StaleBanner(savedAt: saved, now: today),
          const SizedBox(height: 8),
          StaleBanner(savedAt: saved, now: today.add(const Duration(days: 1))),
        ]));
  });

  testWidgets('offline strip in Bangla', (t) async {
    await golden(t, 'offline_strip_bn', StaleBanner(savedAt: saved, now: today), lang: 'bn');
  });

  testWidgets('status badges', (t) async {
    await golden(
        t,
        'badges',
        const Padding(
          padding: EdgeInsets.all(16),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            StatusBadge('RFQ', tone: BadgeTone.neutral),
            StatusBadge('PO · to receive', tone: BadgeTone.info),
            StatusBadge('Part received', tone: BadgeTone.warning),
            StatusBadge('Billed', tone: BadgeTone.success),
            StatusBadge('Return', tone: BadgeTone.danger),
            StatusBadge('Exchange', tone: BadgeTone.brand),
          ]),
        ));
  });

  testWidgets('card with KPIs', (t) async {
    await golden(
        t,
        'kpi_card',
        const Padding(
          padding: EdgeInsets.all(16),
          child: AppCard(
            title: 'Today',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Kpi(label: 'Sales', value: '৳ 48,960', large: true),
              SizedBox(height: 12),
              Row(children: [
                Expanded(child: Kpi(label: 'Bills', value: '14')),
                Expanded(child: Kpi(label: 'Pairs', value: '17')),
                Expanded(child: Kpi(label: 'Avg bill', value: '৳ 3,497')),
              ]),
            ]),
          ),
        ));
  });

  testWidgets('purchase stage bar', (t) async {
    await golden(t, 'stage_bar',
        const StageBar(labels: ['RFQ', 'PO', 'Challan', 'Bill'], current: 2));
  });

  testWidgets('list row', (t) async {
    await golden(
        t,
        'list_row',
        // In a list, as on the Sales tab (rows take their own height).
        ColoredBox(
          color: AppColors.surface,
          child: ListView(shrinkWrap: true, children: const [
            ListRow(
              title: 'DH1-0042 · 2 pairs',
              meta: '14:05 · Rahim · Cash + bKash',
              amount: '৳ 4,780',
              badges: [StatusBadge('Exchange', tone: BadgeTone.info)],
            ),
            ListRow(
              title: 'DH1-0041 · 1 pair',
              meta: '13:52 · Rahim · Cash',
              amount: '− ৳ 2,490',
              amountColor: AppColors.danger,
              badges: [StatusBadge('Return', tone: BadgeTone.danger)],
              divider: false,
            ),
          ]),
        ));
  });
}

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';

/// One bar group: a label and one value per series.
class BarGroup {
  const BarGroup(this.label, this.values, {this.soFar = false, this.readout});
  final String label;
  final List<double> values;

  /// Incomplete period: drawn with the 135° stripe (UISpec.md §2).
  final bool soFar;

  /// Text for the readout line when this bar is tapped.
  final String? readout;
}

/// Bar / grouped-bar chart per UISpec.md §6: bars ≤ 28 px (14 px each in a
/// pair), 4 px rounded tops, `field` baseline, 3 y ticks, one shared axis,
/// tap → exact figure in a readout line above + 2 px `ink` ring.
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    super.key,
    required this.groups,
    required this.colors,
    required this.defaultReadout,
    this.legend,
    this.height = 170,
  });

  final List<BarGroup> groups;

  /// One colour per series, from the chart slots.
  final List<Color> colors;
  final String defaultReadout;

  /// Series names; required when there is more than one series.
  final List<String>? legend;
  final double height;

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> {
  int? _selected;

  @override
  void didUpdateWidget(AppBarChart old) {
    super.didUpdateWidget(old);
    if (old.groups.length != widget.groups.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.groups;
    final series = widget.colors.length;
    final maxV = g.fold<double>(0, (m, x) => x.values.fold(m, (a, b) => b > a ? b : a));
    final top = maxV <= 0 ? 1.0 : _niceCeil(maxV);
    final rodWidth = series == 1 ? 28.0 : 14.0;
    final readout = _selected == null
        ? widget.defaultReadout
        : (g[_selected!].readout ??
            '${g[_selected!].label} · ${g[_selected!].values.map(Fmt.money).join(' · ')}');

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
        liveRegion: true,
        child: Text(readout, style: AppText.meta, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      if (widget.legend != null && series > 1) ...[
        const SizedBox(height: 6),
        Wrap(spacing: 14, children: [
          for (var s = 0; s < series; s++)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, color: widget.colors[s]),
              const SizedBox(width: 5),
              Text(widget.legend![s], style: AppText.meta),
            ]),
        ]),
      ],
      const SizedBox(height: 8),
      SizedBox(
        height: widget.height,
        child: LayoutBuilder(builder: (context, box) {
          // Keep bars inside the width on narrow phones (360 px).
          final perGroup = box.maxWidth / (g.isEmpty ? 1 : g.length);
          final w = (perGroup * 0.7 / series).clamp(3.0, rodWidth);
          return BarChart(
            BarChartData(
              maxY: top,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              groupsSpace: 4,
              barTouchData: BarTouchData(
                enabled: true,
                handleBuiltInTouches: false,
                touchCallback: (event, resp) {
                  if (!event.isInterestedForInteractions || resp?.spot == null) return;
                  if (event is FlTapUpEvent || event is FlPanEndEvent || event is FlLongPressEnd) {
                    setState(() => _selected = resp!.spot!.touchedBarGroupIndex);
                  }
                },
              ),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: top / 2,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: AppColors.chartGrid, strokeWidth: 1),
              ),
              borderData: FlBorderData(
                show: true,
                border: const Border(bottom: BorderSide(color: AppColors.field)),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    interval: top / 2,
                    getTitlesWidget: (v, meta) => Text(Fmt.short(v),
                        style: AppText.micro.copyWith(fontSize: 10)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (v, meta) {
                      final i = v.toInt();
                      if (i < 0 || i >= g.length) return const SizedBox.shrink();
                      // Thin out labels when there are many bars.
                      final step = (g.length / 7).ceil();
                      if (i % step != 0 && i != g.length - 1) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(g[i].label,
                            style: AppText.micro.copyWith(
                                fontSize: 10,
                                color: i == _selected ? AppColors.ink : AppColors.muted)),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < g.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 2,
                    barRods: [
                      for (var s = 0; s < series; s++)
                        BarChartRodData(
                          toY: s < g[i].values.length ? g[i].values[s] : 0,
                          width: w,
                          color: widget.colors[s],
                          gradient: g[i].soFar && s == 0 ? _stripe(widget.colors[s]) : null,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          borderSide: i == _selected
                              ? const BorderSide(color: AppColors.ink, width: 2)
                              : BorderSide.none,
                        ),
                    ],
                  ),
              ],
            ),
            duration: Duration.zero,
          );
        }),
      ),
    ]);
  }

  /// 135° stripe for "so far" bars, made with a repeating hard-stop gradient.
  static LinearGradient _stripe(Color c) => LinearGradient(
        begin: const Alignment(-1, -1),
        end: const Alignment(-0.7, -0.85),
        tileMode: TileMode.repeated,
        colors: [c, c, c == AppColors.chart1 ? AppColors.chart1Stripe : c.withValues(alpha: 0.4),
          c == AppColors.chart1 ? AppColors.chart1Stripe : c.withValues(alpha: 0.4)],
        stops: const [0, 0.5, 0.5, 1],
      );

  /// Rounds the axis maximum up to 1, 2, 2.5 or 5 × 10ⁿ.
  static double _niceCeil(double v) {
    var p = 1.0;
    while (p * 10 <= v) {
      p *= 10;
    }
    for (final m in [1.0, 2.0, 2.5, 5.0, 10.0]) {
      if (m * p >= v) return m * p;
    }
    return 10 * p;
  }
}

/// Horizontal single-hue bars for more than 4 categories (UISpec.md §2):
/// label left, bar with % width, value right.
class HBarList extends StatelessWidget {
  const HBarList({
    super.key,
    required this.rows,
    this.color = AppColors.chart1,
    this.format,
    this.labelWidth = 110,
  });
  final List<(String, double)> rows;
  final Color color;
  final String Function(double)? format;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final maxV = rows.fold<double>(0, (m, r) => r.$2 > m ? r.$2 : m);
    return Column(children: [
      for (final (label, v) in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            SizedBox(
              width: labelWidth,
              child: Text(label, style: AppText.body.copyWith(fontSize: 13),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (_, b) => Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 14,
                    width: maxV <= 0 ? 0 : b.maxWidth * (v / maxV),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 82,
              child: Text(format?.call(v) ?? Fmt.short(v),
                  textAlign: TextAlign.right, style: AppText.bodyStrong.copyWith(fontSize: 13)),
            ),
          ]),
        ),
    ]);
  }
}

/// One slice of a [DonutChart]. [text] is the figure in the legend.
class DonutPart {
  const DonutPart(this.label, this.value, this.color, {this.text});
  final String label;
  final double value;
  final Color color;
  final String? text;
}

/// Donut with the total in the middle and an amount beside every slice
/// (UISpec.md §6): never colour alone, at most five slices. Tapping a slice
/// or its legend row rings it and shows its share in the middle.
class DonutChart extends StatefulWidget {
  const DonutChart({
    super.key,
    required this.parts,
    required this.center,
    required this.centerLabel,
    this.extra = const [],
    this.emptyText,
  });
  final List<DonutPart> parts;
  final String center;
  final String centerLabel;

  /// Rows under the legend with no slice, e.g. hours worked.
  final List<(String, String)> extra;

  /// Shown instead of the chart when every value is zero.
  final String? emptyText;

  /// Up to five [rows] keep their order, so that a category or outlet has
  /// the same colour on every screen. More become the biggest four + "Other".
  static List<DonutPart> top(List<(String, double)> rows, String otherLabel,
      {required String Function(double value, double total) text,
      List<Color> colors = AppColors.chartSlots}) {
    final total = rows.fold<double>(0, (a, r) => a + (r.$2 > 0 ? r.$2 : 0));
    if (rows.length <= 5) {
      return [
        for (final (i, r) in rows.indexed)
          if (r.$2 > 0) DonutPart(r.$1, r.$2, colors[i], text: text(r.$2, total)),
      ];
    }
    final sorted = rows.where((r) => r.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));
    final keep = sorted.length <= 5 ? sorted : sorted.take(4).toList();
    final rest = sorted.skip(keep.length).fold<double>(0, (a, r) => a + r.$2);
    return [
      for (final (i, r) in keep.indexed)
        DonutPart(r.$1, r.$2, AppColors.chartSlots[i], text: text(r.$2, total)),
      if (rest > 0) DonutPart(otherLabel, rest, AppColors.chart5, text: text(rest, total)),
    ];
  }

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart> {
  int? _selected;

  @override
  void didUpdateWidget(DonutChart old) {
    super.didUpdateWidget(old);
    if (old.parts.length != widget.parts.length) _selected = null;
  }

  void _tap(int? i) => setState(() => _selected = _selected == i ? null : i);

  @override
  Widget build(BuildContext context) {
    final parts = widget.parts;
    // Returns can make a figure negative; a slice can't be.
    double v(DonutPart p) => p.value > 0 ? p.value : 0;
    final total = parts.fold<double>(0, (a, p) => a + v(p));
    if (total <= 0 && widget.emptyText != null) {
      return Text(widget.emptyText!, style: AppText.meta);
    }
    final shown = [for (final (i, p) in parts.indexed) if (v(p) > 0) i];
    final sel = _selected != null && _selected! < parts.length ? parts[_selected!] : null;
    final share = sel == null || total <= 0 ? 0 : (v(sel) / total * 100).round();
    Widget legend(int i) {
      final p = parts[i];
      return InkWell(
        onTap: () => _tap(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Container(width: 10, height: 10, color: p.color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(p.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (i == _selected ? AppText.bodyStrong : AppText.body)
                      .copyWith(fontSize: 13)),
            ),
            const SizedBox(width: 6),
            Text(p.text ?? Fmt.pairs(p.value), style: AppText.bodyStrong.copyWith(fontSize: 13)),
          ]),
        ),
      );
    }

    return Row(children: [
      SizedBox(
        width: 116,
        height: 116,
        child: Semantics(
          label: parts.map((p) => '${p.label} ${p.text ?? Fmt.pairs(p.value)}').join(', '),
          child: Stack(alignment: Alignment.center, children: [
            PieChart(
              PieChartData(
                startDegreeOffset: -90,
                centerSpaceRadius: 38,
                sectionsSpace: shown.length > 1 ? 1.5 : 0,
                pieTouchData: PieTouchData(touchCallback: (e, r) {
                  final i = r?.touchedSection?.touchedSectionIndex ?? -1;
                  if (e is FlTapUpEvent && i >= 0 && i < shown.length) _tap(shown[i]);
                }),
                sections: total <= 0
                    ? [
                        PieChartSectionData(
                            value: 1, color: AppColors.line, radius: 18, showTitle: false),
                      ]
                    : [
                        for (final i in shown)
                          PieChartSectionData(
                            value: v(parts[i]),
                            color: parts[i].color,
                            radius: i == _selected ? 20 : 18,
                            showTitle: false,
                            borderSide: i == _selected
                                ? const BorderSide(color: AppColors.ink, width: 2)
                                : BorderSide.none,
                          ),
                      ],
              ),
              duration: Duration.zero,
            ),
            IgnorePointer(
              child: SizedBox(
                width: 70,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  FittedBox(
                    child: Text(sel == null ? widget.center : '$share%',
                        style: AppText.title.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text(sel?.label ?? widget.centerLabel,
                      style: AppText.micro.copyWith(fontSize: 10),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ]),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(children: [
          for (var i = 0; i < parts.length; i++) legend(i),
          for (final (l, x) in widget.extra)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                const SizedBox(width: 16),
                Expanded(child: Text(l, style: AppText.body.copyWith(fontSize: 13))),
                Text(x, style: AppText.bodyStrong.copyWith(fontSize: 13)),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

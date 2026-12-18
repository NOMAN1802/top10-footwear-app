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

/// Stacked share bar + legend (Home payment split, UISpec.md §2 order).
class SplitBar extends StatelessWidget {
  const SplitBar({super.key, required this.parts, this.percent = false});

  /// Legend shows each part's share (Reports) instead of its amount (Home).
  final bool percent;

  /// (label, value, colour) in fixed chart order.
  final List<(String, double, Color)> parts;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<double>(0, (a, p) => a + (p.$2 > 0 ? p.$2 : 0));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: 8,
          child: Row(children: [
            for (final p in parts)
              if (p.$2 > 0 && total > 0)
                Expanded(flex: (p.$2 / total * 1000).round().clamp(1, 1000), child: Container(color: p.$3)),
            if (total <= 0) Expanded(child: Container(color: AppColors.line)),
          ]),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(runSpacing: 4, children: [
        for (final p in parts)
          SizedBox(
            width: 150,
            child: Row(children: [
              Container(width: 10, height: 10, color: p.$3),
              const SizedBox(width: 6),
              Expanded(child: Text(p.$1, style: AppText.meta.copyWith(color: AppColors.ink2))),
              Text(
                  percent
                      ? '${total <= 0 ? 0 : (p.$2 / total * 100).round()}%'
                      : Fmt.pairs(p.$2),
                  style: percent
                      ? AppText.bodyStrong.copyWith(fontSize: 13)
                      : AppText.meta.copyWith(color: AppColors.ink)),
              const SizedBox(width: 12),
            ]),
          ),
      ]),
    ]);
  }
}

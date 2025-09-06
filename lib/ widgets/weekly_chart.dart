import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// WeeklyChart
/// - Accepts 7-point series for steps & calories
/// - Accepts List<num> (int ya double dono) and converts internally
/// - Auto Y-range with padding; safe defaults if data is all zeros
/// - fl_chart ke mukhtalif versions ke saath compatible (no tooltipBgColor usage)
class WeeklyChart extends StatelessWidget {
  /// 7 points (Sun..Sat). num so we can pass int OR double.
  final List<num> steps;     // len = 7
  final List<num> calories;  // len = 7

  /// Optional: manual Y-axis override
  final double? minY;
  final double? maxY;

  /// Styling
  final Color stepsColor;
  final Color caloriesColor;
  final bool smooth;      // isCurved lines
  final bool showDots;    // show data dots
  final bool showGrid;

  const WeeklyChart({
    super.key,
    required this.steps,
    required this.calories,
    this.minY,
    this.maxY,
    this.stepsColor = Colors.green,
    this.caloriesColor = Colors.blue,
    this.smooth = true,
    this.showDots = false,
    this.showGrid = true,
  });

  @override
  Widget build(BuildContext context) {
    // ---- Ensure length = 7 (pad/trim safely) ----
    List<num> _fixLen(List<num> raw) {
      if (raw.length == 7) return raw;
      final out = List<num>.filled(7, 0);
      for (var i = 0; i < 7 && i < raw.length; i++) {
        out[i] = raw[i];
      }
      return out;
    }

    final s = _fixLen(steps).map((e) => e.toDouble()).toList(growable: false);
    final c = _fixLen(calories).map((e) => e.toDouble()).toList(growable: false);

    // ---- Spots ----
    final stepSpots = List<FlSpot>.generate(7, (i) => FlSpot(i.toDouble(), s[i]));
    final calSpots  = List<FlSpot>.generate(7, (i) => FlSpot(i.toDouble(), c[i]));

    // ---- Y-range (auto if not provided) ----
    final allVals = [...s, ...c];
    final allMax = (allVals.isEmpty) ? 0.0 : allVals.reduce((a, b) => a > b ? a : b);

    // If all zeros, give some headroom
    double autoMax = allMax == 0 ? 10.0 : allMax;
    const double autoMin = 0.0;
    // Padding ~ 15%
    final pad = (autoMax - autoMin) * 0.15;
    autoMax += pad;

    final yMin = minY ?? autoMin;
    final yMax = maxY ?? autoMax;

    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 6,
          minY: yMin,
          maxY: yMax,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              // Kuch fl_chart versions me tooltipBgColor nahi hota; is liye omit.
              getTooltipItems: (touchedSpots) => touchedSpots.map((t) {
                final day = days[t.x.toInt().clamp(0, 6)];
                final val = t.y.toStringAsFixed(0);
                final label = t.barIndex == 0 ? 'Calories' : 'Steps';
                return LineTooltipItem(
                  '$day\n$label: $val',
                  const TextStyle(fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            // 0: Calories (blue)
            LineChartBarData(
              spots: calSpots,
              isCurved: smooth,
              color: caloriesColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: showDots),
            ),
            // 1: Steps (green)
            LineChartBarData(
              spots: stepSpots,
              isCurved: smooth,
              color: stepsColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: showDots),
            ),
          ],
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                getTitlesWidget: (v, meta) => Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(days[(v.toInt()) % 7]),
                ),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: _computeInterval(yMax), // smarter tick interval
                getTitlesWidget: (v, meta) => Text(
                  v.toInt().toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: showGrid,
            drawVerticalLine: false,
            horizontalInterval: _computeInterval(yMax),
            getDrawingHorizontalLine: (value) => FlLine(
              color: Theme.of(context).dividerColor.withOpacity(.5),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  // Reasonable grid/tick interval based on maxY
  double _computeInterval(double maxY) {
    if (maxY <= 10) return 2;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 250) return 50;
    if (maxY <= 500) return 100;
    return 200;
  }
}
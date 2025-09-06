import 'package:flutter/material.dart';
import 'weekly_chart.dart';

enum MetricToggle { both, steps, calories }

class WeeklyChartWrap extends StatefulWidget {
  final List<num> steps;     // len = 7
  final List<num> calories;  // len = 7

  const WeeklyChartWrap({
    super.key,
    required this.steps,
    required this.calories,
  });

  @override
  State<WeeklyChartWrap> createState() => _WeeklyChartWrapState();
}

class _WeeklyChartWrapState extends State<WeeklyChartWrap> {
  MetricToggle _metric = MetricToggle.both;

  @override
  Widget build(BuildContext context) {
    final stepsSeries = _metric == MetricToggle.calories
        ? List<num>.filled(7, 0)
        : widget.steps;
    final caloriesSeries = _metric == MetricToggle.steps
        ? List<num>.filled(7, 0)
        : widget.calories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Both'),
              selected: _metric == MetricToggle.both,
              onSelected: (_) => setState(() => _metric = MetricToggle.both),
              avatar: const Icon(Icons.timeline, size: 18),
            ),
            ChoiceChip(
              label: const Text('Steps'),
              selected: _metric == MetricToggle.steps,
              onSelected: (_) => setState(() => _metric = MetricToggle.steps),
              avatar: const Icon(Icons.directions_walk, size: 18),
            ),
            ChoiceChip(
              label: const Text('Calories'),
              selected: _metric == MetricToggle.calories,
              onSelected: (_) =>
                  setState(() => _metric = MetricToggle.calories),
              avatar: const Icon(Icons.local_fire_department, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 12),
        WeeklyChart(
          steps: stepsSeries,
          calories: caloriesSeries,
        ),
      ],
    );
  }
}
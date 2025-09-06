import 'package:flutter/foundation.dart';
import '../data/models/activity.dart';
import '../core/utils/date_utils.dart';

class DashboardProvider extends ChangeNotifier {

  // ---- Add these inside DashboardProvider class ----
  int todaySteps = 0;
  int todayCalories = 0;
  int activeMinutes = 0;
  int workoutsCount = 0;

  List<int> weekSteps = List.filled(7, 0);
  List<int> weekCalories = List.filled(7, 0);
  List<int> weekMinutes = List.filled(7, 0);

  Future<void> computeFromActivities(List<Map<String, dynamic>> items) async {
    // items: har activity map with at least: date(DateTime), steps(int?), calories(int?), minutes(int?)
    final now = DateTime.now();
    final todayKey = DateTime(now.year, now.month, now.day);

    // Sunday ko week start le rahe:
    final weekStart = todayKey.subtract(Duration(days: todayKey.weekday % 7));

    todaySteps = 0; todayCalories = 0; activeMinutes = 0; workoutsCount = 0;
    weekSteps = List.filled(7, 0);
    weekCalories = List.filled(7, 0);
    weekMinutes = List.filled(7, 0);

    for (final e in items) {
      final d = (e['date'] as DateTime).toLocal();
      final dayKey = DateTime(d.year, d.month, d.day);
      final isToday = dayKey == todayKey;
      final wIndex = dayKey.difference(weekStart).inDays;
      if (wIndex >= 0 && wIndex < 7) {
        weekSteps[wIndex] += (e['steps'] ?? 0) as int;
        weekCalories[wIndex] += (e['calories'] ?? 0) as int;
        weekMinutes[wIndex] += (e['minutes'] ?? 0) as int;
      }
      if (isToday) {
        todaySteps += (e['steps'] ?? 0) as int;
        todayCalories += (e['calories'] ?? 0) as int;
        activeMinutes += (e['minutes'] ?? 0) as int;
        workoutsCount += 1;
      }
    }
    notifyListeners();
  }

  int todayWorkouts = 0;

  List<double> weeklyCalories = List.filled(7, 0);
  List<int> weeklySteps = List.filled(7, 0);
//ye function poore week ki activities le kar
// → unko tod kar aaj ka total + week ke din-din ka breakdown nikalta hai.
  void recompute(List<Activity> weekActs) {
    final start = D.startOfWeek(DateTime.now());
    final todayStr = D.ymd(DateTime.now());

    int tSteps = 0, tCalories = 0, tWorkouts = 0;
    final cal = List<double>.filled(7, 0);
    final steps = List<int>.filled(7, 0);

    for (final a in weekActs) {
      final idx = a.date.difference(start).inDays;
      if (idx >= 0 && idx < 7) {
        cal[idx] += a.calories.toDouble();
        steps[idx] += a.steps;
      }
      if (D.ymd(a.date) == todayStr) {
        tSteps += a.steps;
        tCalories += a.calories;
        tWorkouts += 1;
      }
    }

    todaySteps = tSteps;
    todayCalories = tCalories;
    todayWorkouts = tWorkouts;
    weeklyCalories = cal;
    weeklySteps = steps;
    notifyListeners();
  }

  double progressAgainst(int target, String metric) {
    if (target <= 0) return 0;
    final v = switch (metric) {
      'steps' => todaySteps.toDouble(),
      'calories' => todayCalories.toDouble(),
      _ => todayWorkouts.toDouble(),
    };
    return (v / target).clamp(0, 1);
  }
}

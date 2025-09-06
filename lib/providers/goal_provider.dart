// lib/providers/goal_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/models/goal.dart';
import '../data/repositories/goal_repository.dart';
import '../data/repositories/activity_repository.dart';
import '../data/services/notification_service.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';

class GoalProvider extends ChangeNotifier {
  final GoalRepository repo;
  final ActivityRepository activityRepo;
  final String uid;

  StreamSubscription? _sub;
  Goal? _goal;
  Goal? get goal => _goal;

  GoalProvider({
    required this.repo,
    required this.activityRepo,
    required this.uid,
  }) {
    _sub = repo.watch(uid).listen((g) {
      _goal = g;
      notifyListeners();
    });
  }

  Future<void> setGoal(Goal g) async {
    await repo.upsert(uid, g);
    _goal = g;
    notifyListeners();

    // ⬇️ updated line: schedule from "HH:mm" string
    await NotificationService.scheduleDailyFromString(g.reminderTime);
  }

  /// Evaluate today's totals vs goal and send notification + update streak
  Future<void> evaluateTodayAndNotify() async {
    final g = _goal;
    if (g == null || !g.active) return;
    final totals = await activityRepo.totalsForDay(uid, DateTime.now());
    final metric = g.metric;
    final target = g.target;

    bool achieved = switch (metric) {
      'steps' => (totals['steps'] ?? 0) >= target,
      'calories' => (totals['calories'] ?? 0) >= target,
      _ => (totals['workouts'] ?? 0) >= target,
    };

    if (achieved) {
      final updated = await repo.updateStreakOnAchieved(uid, g);
      await NotificationService.showNow(
        title: 'Goal achieved 🎉',
        body: 'You hit your $metric goal today! Streak: ${updated.streakCurrent}',
        id: AppConst.notifGoalAchievedId,
      );
      _goal = updated;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
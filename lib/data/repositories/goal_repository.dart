import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../models/goal.dart';

class GoalRepository {
  final FirebaseFirestore _fs;

  GoalRepository(this._fs);

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _fs.collection('users').doc(uid).collection('goals').doc(
          AppConst.defaultGoalDoc);

  Stream<Goal?> watch(String uid) =>
      _doc(uid).snapshots().map((d) =>
      d.data() == null ? null : Goal.fromMap(d.data()!));

  Future<void> upsert(String uid, Goal g) async {
    await _doc(uid).set(g.toMap(), SetOptions(merge: true));
  }

  /// Update streak info when user achieves goal today
  Future<Goal> updateStreakOnAchieved(String uid, Goal g) async {
    final today = D.ymd(DateTime.now());
    int newCurrent = g.streakCurrent;
    int newBest = g.streakBest;

    // if already marked achieved today, return
    if (g.lastAchievedDate == today) return g;

    // if yesterday was last achieved -> continue streak; else reset to 1
    final yesterday = D.ymd(DateTime.now().subtract(const Duration(days: 1)));
    if (g.lastAchievedDate == yesterday) {
      newCurrent = g.streakCurrent + 1;
    } else {
      newCurrent = 1;
    }
    if (newCurrent > newBest) newBest = newCurrent;

    final updated = g.copyWith(
      streakCurrent: newCurrent,
      streakBest: newBest,
      lastAchievedDate: today,
    );
    await upsert(uid, updated);
    return updated;
  }
}
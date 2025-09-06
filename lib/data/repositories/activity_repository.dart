import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/date_utils.dart';
import '../models/activity.dart';

class ActivityRepository {
  final FirebaseFirestore _fs;
  ActivityRepository(this._fs);

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _fs.collection('users').doc(uid).collection('activities');

  Future<void> add(String uid, Activity a) async {
    await _col(uid).doc(a.id).set(a.toMap(), SetOptions(merge: true));
  }

  Stream<List<Activity>> watchWeek(String uid, DateTime weekStart) {
    final days = D.weekDays(weekStart);
    return _col(uid)
        .where('date', isGreaterThanOrEqualTo: days.first)
        .where('date', isLessThanOrEqualTo: days.last)
        .snapshots()
        .map((s) => s.docs
        .map((d) => Activity.fromDoc(d.id, d.data()))
        .toList());
  }

  Future<Map<String, int>> totalsForDay(String uid, DateTime day) async {
    final ds = D.ymd(day);
    final q = await _col(uid).where('date', isEqualTo: ds).get();
    int steps = 0, calories = 0, workouts = q.docs.length;
    for (var d in q.docs) {
      final m = d.data();
      steps += (m['steps'] ?? 0) as int;
      calories += (m['calories'] ?? 0) as int;
    }
    return {'steps': steps, 'calories': calories, 'workouts': workouts};
  }
}

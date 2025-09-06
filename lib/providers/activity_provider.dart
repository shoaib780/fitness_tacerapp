  import 'dart:async';
  import 'package:flutter/foundation.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
  import '../data/models/activity.dart';
  import '../data/repositories/activity_repository.dart';
  import '../core/utils/date_utils.dart';

 // ActivityProvider ka role
  //ye ek state manager hai jo:
  //Firestore (ActivityRepository) se activities ka data stream karta hai
  //usko memory me rakhta hai
//aur jab bhi data change ho → notifyListeners() karke UI ko update kar deta hai

  class ActivityProvider extends ChangeNotifier {
    final ActivityRepository repo;
    final String uid;

    ActivityProvider({required this.repo, required this.uid}) {
      _listenWeek();
    }

    StreamSubscription? _sub;
    DateTime _weekStart = D.startOfWeek(DateTime.now());
    List<Activity> _weekActivities = [];
    bool loading = true;

    List<Activity> get weekActivities => _weekActivities;
    DateTime get weekStart => _weekStart;

    void _listenWeek() {
      _sub?.cancel();
      loading = true;
      notifyListeners();
      _sub = repo.watchWeek(uid, _weekStart).listen((list) {
        _weekActivities = list;
        loading = false;
        notifyListeners();//UI auto refresh
      });
    }

    void goToCurrentWeek() {
      _weekStart = D.startOfWeek(DateTime.now());
      _listenWeek();
    }

    void goToPrevWeek() {
      _weekStart = _weekStart.subtract(const Duration(days: 7));
      _listenWeek();
    }

    void goToNextWeek() {
      _weekStart = _weekStart.add(const Duration(days: 7));
      _listenWeek();
    }

    Future<void> addActivity(Activity a) async {
      await repo.add(uid, a);
    }

    @override
    void dispose() {
      _sub?.cancel();
      super.dispose();
    }
  }

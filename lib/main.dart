// lib/main.dart
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart' show kReleaseMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'app.dart';
import 'data/services/auth_service.dart';
import 'data/services/notification_service.dart'; // <- conditional export barrel
import 'data/repositories/activity_repository.dart';
import 'data/repositories/goal_repository.dart';
import 'providers/activity_provider.dart';
import 'providers/goal_provider.dart';
import 'providers/dashboard_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- Firebase init (web + android) ---
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Agar web config galat ho to friendly fallback dikha do:
    if (kIsWeb) {
      runApp(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Firebase (web) not configured correctly:\n$e',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ));
      return;
    } else {
      rethrow;
    }
  }

  // --- Notifications ---
  // Web par ye stub (no-op) call ho jayega; Android par real init.
  await NotificationService.init();

  // --- Auth: anonymous (enable in Firebase Console for Web too) ---
  final auth = AuthService();
  final user = await auth.signInAnonymously();
  final uid = user.uid;

  // --- Repos (Firestore) ---
  final fs = FirebaseFirestore.instance;
  final activityRepo = ActivityRepository(fs);
  final goalRepo = GoalRepository(fs);

  // --- App bootstrap with DevicePreview + Providers ---
  runApp(

    DevicePreview(
      enabled: !kReleaseMode, // Debug/Profile = ON, Release = OFF
       // Provider = ek box jisme data + logic rakha hai.
        //MultiProvider = ek hi jagah multiple boxes ek sath rakh do, aur poora app unko access kar sake.
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DashboardProvider()),
          ChangeNotifierProvider(
            create: (_) => ActivityProvider(repo: activityRepo, uid: uid),
          ),
          ChangeNotifierProvider(
            create: (_) => GoalProvider(
              repo: goalRepo,
              activityRepo: activityRepo,
              uid: uid,
            ),
          ),
        ],
        child: const App(), // <- IMPORTANT: App render karein, Scaffold() nahi
      ),
    ),
  );
}
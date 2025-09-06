import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'ui/pages/splash_page.dart';
import 'ui/pages/dashboard_page.dart';
import 'ui/pages/log_activity_page.dart';
import 'ui/pages/goals_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fitness Tracker',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      initialRoute: '/splash',
      //routes ek centralized map (dictionary) hoti hai jo tumhare app ke har screen ka short name (string) rakhti ha
      routes: {
        '/splash': (_) => const SplashPage(),
        '/dashboard': (_) => const DashboardPage(),
        '/log': (_) => const LogActivityPage(),
        '/goals': (_) => const GoalsPage(),
      },
    );
  }
}

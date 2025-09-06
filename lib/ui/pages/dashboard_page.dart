import 'package:fitness_tracer_app/%20widgets/activity_tile.dart';
import 'package:fitness_tracer_app/%20widgets/stat_ring.dart';
import 'package:fitness_tracer_app/%20widgets/weekly_chart_wrap.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import '../../providers/activity_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/goal_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Future<void> _onRefresh() async {
    context.read<ActivityProvider>().goToCurrentWeek();
    await context.read<GoalProvider>().evaluateTodayAndNotify();
  }

  @override
  Widget build(BuildContext context) {
    final activityProv = context.watch<ActivityProvider>();
    final dash = context.watch<DashboardProvider>();
    final goalProv = context.watch<GoalProvider>();

    // Aggregates ko recompute jab bhi week activities change hon
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().recompute(activityProv.weekActivities);
    });

    final goal = goalProv.goal;

    final todaySteps = dash.todaySteps;
    final todayCalories = dash.todayCalories;
    final todayWorkouts = dash.todayWorkouts;

    // --- Goal progress (compact) ---
    double progress = 0;
    String goalTitle = 'Goal';
    int streakCurrent = 0, streakBest = 0, remainingSteps = 0;
    if (goal != null) {
      progress = dash.progressAgainst(goal.target, goal.metric); // 0..1
      goalTitle = 'Goal: ${goal.metric} ${goal.target}';
      streakCurrent = goal.streakCurrent;
      streakBest = goal.streakBest;
      if (goal.metric.toString().toLowerCase().contains('step')) {
        remainingSteps = (goal.target - todaySteps).clamp(0, 1 << 30);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/goals'),
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Goals',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/log'),
        icon: const Icon(Icons.add),
        label: const Text('Log Activity'),
      ),

      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            // FAB overlap avoid
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ======= KPI GRID (COMPACT) =======
                _KpiGrid(
                  items: [
                    _KpiData(
                      icon: Icons.directions_walk,
                      label: 'Steps (Today)',
                      value: '$todaySteps',
                    ),
                    _KpiData(
                      icon: Icons.local_fire_department,
                      label: 'Calories',
                      value: '$todayCalories kcal',
                      color: Colors.deepOrange,
                    ),
                    _KpiData(
                      icon: Icons.fitness_center,
                      label: 'Workouts',
                      value: '$todayWorkouts',
                      color: Colors.green,
                    ),
                    _KpiData(
                      icon: Icons.flag,
                      label: 'Goal',
                      value: '${(progress * 100).clamp(0, 100).round()}%',
                      color: Colors.indigo,
                    ),
                  ],
                ),


                // ======= GOAL CARD (COMPACT + BEAUTIFUL) =======
                if (goal != null)
                  _MiniGoalCard(
                    title: goalTitle,
                    progress: progress,
                    todaySteps: todaySteps,
                    todayCalories: todayCalories,
                    todayWorkouts: todayWorkouts,
                    streakCurrent: streakCurrent,
                    streakBest: streakBest,
                    remainingSteps: remainingSteps,
                  ),

                const SizedBox(height: 10),

                // ======= WEEK CHART (same) =======
                Card(
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Theme.of(context).dividerColor.withOpacity(.22),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: WeeklyChartWrap(
                      steps: dash.weeklySteps,       // List<num> len=7
                      calories: dash.weeklyCalories, // List<num> len=7
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: activityProv.goToPrevWeek,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Prev Week'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: activityProv.goToNextWeek,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next Week'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text('Recent activities',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                const _RecentActivitiesList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ----------------------- KPI GRID (COMPACT & RESPONSIVE) ------------------ */

class _KpiData {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;
  _KpiData({required this.icon, required this.label, required this.value, this.color});
}

class _KpiGrid extends StatelessWidget {
  final List<_KpiData> items;
  const _KpiGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, c) {
      final w = c.maxWidth;
      // Phones: 2 cols; wider (>=480) pe 3 cols
      final cols = w >= 480 ? 3 : 2;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          // Chhota, fixed height: 56
          mainAxisExtent: 56,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) {
          final k = items[i];
          return _KpiTile(icon: k.icon, label: k.label, value: k.value, color: k.color);
        },
      );
    });
  }
}

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;
  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderCol = Theme.of(context).dividerColor.withOpacity(.22);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Color.alphaBlend((color ?? cs.primary).withOpacity(.02), cs.surface),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderCol),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: (color ?? cs.primary).withOpacity(.12),
            foregroundColor: color ?? cs.primary,
            child: Icon(icon, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    decoration: TextDecoration.none,
                    letterSpacing: .2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------------- MINI GOAL CARD (COMPACT) ---------------------- */

class _MiniGoalCard extends StatelessWidget {
  final String title;
  final double progress; // 0..1
  final int todaySteps;
  final int todayCalories;
  final int todayWorkouts;
  final int streakCurrent;
  final int streakBest;
  final int remainingSteps;

  const _MiniGoalCard({
    required this.title,
    required this.progress,
    required this.todaySteps,
    required this.todayCalories,
    required this.todayWorkouts,
    required this.streakCurrent,
    required this.streakBest,
    required this.remainingSteps,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderCol = Theme.of(context).dividerColor.withOpacity(.22);
    final pct = (progress * 100).clamp(0, 100).round();

    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(cs.primary.withOpacity(.04), cs.surface),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderCol),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          // Ring (small)
          SizedBox(
            width: 64,
            child: Center(
              child: StatRing(
                progress: progress,
                size: 56,
                label: '', // label chhota/blank to keep clean
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Right content (tight)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title + progress pill
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    _pill('$pct%', cs),
                  ],
                ),
                const SizedBox(height: 6),

                // Streak chips (mini)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _pill('Streak: $streakCurrent', cs),
                    _pill('Best: $streakBest', cs),
                  ],
                ),
                const SizedBox(height: 6),

                // One-line tip (compact)
                Text(
                  remainingSteps > 0
                      ? 'Tip: $remainingSteps steps baqi — 10 min walk 💪'
                      : 'Great! Goal complete ✅',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),

                // One-line today summary (bullets)
                Text(
                  'Today — Steps: $todaySteps · Cal: $todayCalories · Wkts: $todayWorkouts',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(.8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.primary.withOpacity(.15)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: cs.onSurface.withOpacity(.85),
          fontWeight: FontWeight.w600,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

/* ------------------------- Recent Activities Section ---------------------- */

class _RecentActivitiesList extends StatelessWidget {
  const _RecentActivitiesList();

  @override
  Widget build(BuildContext context) {
    final acts = context.watch<ActivityProvider>().weekActivities;

    if (acts.isEmpty) {
      return Card(
        elevation: .5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).dividerColor.withOpacity(.22)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const Text('No activities this week.'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/log'),
                icon: const Icon(Icons.add),
                label: const Text('Log your first activity'),
              ),
            ],
          ),
        ),
      );
    }

    final sorted = [...acts]..sort((a, b) => b.date.compareTo(a.date));

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (ctx, i) {
        final a = sorted[i];
        return ActivityTile(
          activity: a,
          onTap: () {}, // TODO: detail page
        );
      },
    );
  }
}

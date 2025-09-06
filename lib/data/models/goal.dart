class Goal {
  final String metric;      // steps | calories | workouts
  final int target;
  final String period;      // daily | weekly (we’ll use daily for MVP)
  final bool active;
  final String reminderTime; // "HH:mm", e.g., "20:00"
  final int streakCurrent;
  final int streakBest;
  final String? lastAchievedDate; // YYYY-MM-DD

  Goal({
    required this.metric,
    required this.target,
    this.period = 'daily',
    this.active = true,
    this.reminderTime = '20:00',
    this.streakCurrent = 0,
    this.streakBest = 0,
    this.lastAchievedDate,
  });

  Map<String, dynamic> toMap() => {
    'metric': metric,
    'target': target,
    'period': period,
    'active': active,
    'reminderTime': reminderTime,
    'streakCurrent': streakCurrent,
    'streakBest': streakBest,
    'lastAchievedDate': lastAchievedDate,
  };

  factory Goal.fromMap(Map<String, dynamic> m) => Goal(
    metric: (m['metric'] ?? 'workouts') as String,
    target: (m['target'] ?? 1) as int,
    period: (m['period'] ?? 'daily') as String,
    active: (m['active'] ?? true) as bool,
    reminderTime: (m['reminderTime'] ?? '20:00') as String,
    streakCurrent: (m['streakCurrent'] ?? 0) as int,
    streakBest: (m['streakBest'] ?? 0) as int,
    lastAchievedDate: m['lastAchievedDate'] as String?,
  );

  Goal copyWith({
    String? metric,
    int? target,
    String? period,
    bool? active,
    String? reminderTime,
    int? streakCurrent,
    int? streakBest,
    String? lastAchievedDate,
  }) =>
      Goal(
        metric: metric ?? this.metric,
        target: target ?? this.target,
        period: period ?? this.period,
        active: active ?? this.active,
        reminderTime: reminderTime ?? this.reminderTime,
        streakCurrent: streakCurrent ?? this.streakCurrent,
        streakBest: streakBest ?? this.streakBest,
        lastAchievedDate: lastAchievedDate ?? this.lastAchievedDate,
      );
}
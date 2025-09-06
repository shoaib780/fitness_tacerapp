class Activity {
  final String id;
  final DateTime date;
  final String type; // walk, run, gym, yoga, custom
  final int durationMin;
  final int calories;
  final int steps;
  final String source; // manual

  Activity({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMin,
    required this.calories,
    this.steps = 0,
    this.source = 'manual',
  });

  Map<String, dynamic> toMap() =>
      {
        'date': date.toIso8601String().substring(0, 10),
        'type': type,
        'durationMin': durationMin,
        'calories': calories,
        'steps': steps,
        'source': source,
        'createdAt': DateTime.now(),
        'updatedAt': DateTime.now(),
      };

  factory Activity.fromDoc(String id, Map<String, dynamic> m) =>
      Activity(
        id: id,
        date: DateTime.parse('${m['date']}T00:00:00'),
        type: (m['type'] ?? 'walk') as String,
        durationMin: (m['durationMin'] ?? 0) as int,
        calories: (m['calories'] ?? 0) as int,
        steps: (m['steps'] ?? 0) as int,
        source: (m['source'] ?? 'manual') as String,
      );
}
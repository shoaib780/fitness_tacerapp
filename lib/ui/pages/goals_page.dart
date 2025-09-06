import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/goal.dart';
import '../../../providers/goal_provider.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  String metric = 'workouts';
  int target = 1;
  String reminder = '20:00';
  bool active = true;

  @override
  void initState() {
    super.initState();
    final g = context.read<GoalProvider>().goal;
    if (g != null) {
      metric = g.metric;
      target = g.target;
      reminder = g.reminderTime;
      active = g.active;
    }
  }

  Future<void> _pickTime() async {
    final hm = reminder.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: int.parse(hm[0]), minute: int.parse(hm[1])),
    );
    if (picked != null) {
      setState(() => reminder = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalProv = context.watch<GoalProvider>();
    final current = goalProv.goal;

    return Scaffold(
      appBar: AppBar(title: const Text('Goals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: metric,
            decoration: const InputDecoration(labelText: 'Metric'),
            items: const [
              DropdownMenuItem(value: 'workouts', child: Text('Workouts per day')),
              DropdownMenuItem(value: 'steps', child: Text('Steps per day')),
              DropdownMenuItem(value: 'calories', child: Text('Calories per day')),
            ],
            onChanged: (v) => setState(() => metric = v ?? 'workouts'),
          ),
          TextFormField(
            initialValue: '$target',
            decoration: const InputDecoration(labelText: 'Target'),
            keyboardType: TextInputType.number,
            onChanged: (v) => target = int.tryParse(v) ?? target,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily Reminder Time'),
            subtitle: Text(reminder),
            trailing: IconButton(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            value: active,
            onChanged: (v) => setState(() => active = v),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Save Goal'),
            onPressed: () async {
              final g = Goal(
                metric: metric,
                target: target,
                active: active,
                reminderTime: reminder,
              );
              await goalProv.setGoal(g);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Goal saved & reminder scheduled.')),
              );
              Navigator.pop(context);
            },
          ),
          if (current != null) ...[
            const SizedBox(height: 24),
            Text('Current: ${current.metric} ${current.target} • Streak ${current.streakCurrent} (Best ${current.streakBest})'),
          ]
        ],
      ),
    );
  }
}

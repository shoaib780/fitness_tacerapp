import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../data/models/activity.dart';
import '../../../providers/activity_provider.dart';
import '../../../providers/goal_provider.dart';

class LogActivityPage extends StatefulWidget {
  const LogActivityPage({super.key});

  @override
  State<LogActivityPage> createState() => _LogActivityPageState();
}

class _LogActivityPageState extends State<LogActivityPage> {
  final _formKey = GlobalKey<FormState>();
  String type = 'walk';
  int duration = 30, calories = 120, steps = 0;

  // Optional: reuse uuid instance
  final _uuid = const Uuid();

  @override
  Widget build(BuildContext context) {
    final activityProv = context.read<ActivityProvider>();
    final goalProv = context.read<GoalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Log Activity')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'walk', child: Text('Walk')),
                DropdownMenuItem(value: 'run', child: Text('Run')),
                DropdownMenuItem(value: 'gym', child: Text('Gym')),
                DropdownMenuItem(value: 'yoga', child: Text('Yoga')),
                DropdownMenuItem(value: 'custom', child: Text('Custom')),
              ],
              onChanged: (v) => setState(() => type = v ?? 'walk'),
            ),
            TextFormField(
              initialValue: '$duration',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (min)'),
              validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Invalid',
              onSaved: (v) => duration = int.parse(v!),
            ),
            TextFormField(
              initialValue: '$calories',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Calories'),
              onSaved: (v) => calories = int.parse(v!),
            ),
            TextFormField(
              initialValue: '$steps',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Steps (optional)'),
              onSaved: (v) => steps = int.tryParse(v ?? '0') ?? 0,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Save'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                _formKey.currentState!.save();

                final a = Activity(
                  id: _uuid.v4(), // ✅ fixed
                  date: DateTime.now(),
                  type: type,
                  durationMin: duration,
                  calories: calories,
                  steps: steps,
                );

                await activityProv.addActivity(a);

                // After saving, evaluate goal and possibly notify
                await goalProv.evaluateTodayAndNotify();

                if (!mounted) return;
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
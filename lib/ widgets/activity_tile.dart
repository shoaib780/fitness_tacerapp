// lib/ui/widgets/activity_tile.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fitness_tracer_app/data/models/activity.dart';

class ActivityTile extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ActivityTile({
    super.key,
    required this.activity,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _iconForType(activity.type);
    final color = _colorForType(activity.type, Theme.of(context).colorScheme.primary);
    final dateStr = DateFormat('EEE, dd MMM').format(activity.date);
    final title = _capitalize(activity.type);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: color.withOpacity(0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$dateStr • ${activity.durationMin} min'),
              const SizedBox(height: 2),
              Text('🔥 ${activity.calories}  •  👣 ${activity.steps}'),
            ],
          ),
        ),
        trailing: (onEdit != null || onDelete != null)
            ? PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit' && onEdit != null) onEdit!();
            if (v == 'delete' && onDelete != null) onDelete!();
          },
          itemBuilder: (ctx) => [
            if (onEdit != null)
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
            if (onDelete != null)
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
          ],
          icon: const Icon(Icons.more_vert),
        )
            : null,
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'walk':
        return Icons.directions_walk_rounded;
      case 'run':
        return Icons.directions_run_rounded;
      case 'gym':
        return Icons.fitness_center_rounded;
      case 'yoga':
        return Icons.self_improvement_rounded;
      default:
        return Icons.sports_martial_arts_rounded;
    }
  }

  Color _colorForType(String type, Color fallback) {
    switch (type.toLowerCase()) {
      case 'walk':
        return Colors.green;
      case 'run':
        return Colors.redAccent;
      case 'gym':
        return Colors.deepPurple;
      case 'yoga':
        return Colors.teal;
      default:
        return fallback;
    }
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }
}
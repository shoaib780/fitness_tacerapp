import 'package:flutter/material.dart';

class StatRing extends StatelessWidget {
  final double progress; // 0..1
  final double size;
  final String label;
  const StatRing({super.key, required this.progress, this.size = 80, this.label = ''});

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).toStringAsFixed(0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$pct%', style: Theme.of(context).textTheme.titleMedium),
              if (label.isNotEmpty) Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

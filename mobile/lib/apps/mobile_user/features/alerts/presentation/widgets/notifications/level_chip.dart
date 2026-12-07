import 'package:flutter/material.dart';

class LevelChip extends StatelessWidget {
  final bool critical;
  const LevelChip({super.key, required this.critical});

  @override
  Widget build(BuildContext context) {
    final c = critical ? Colors.red : Colors.orange.shade800;
    return Chip(
      label: Text(critical ? 'Critical' : 'Warning'),
      avatar: Icon(
        critical ? Icons.priority_high : Icons.report_problem,
        size: 16,
        color: c,
      ),
      side: BorderSide(color: c.withValues(alpha: .3)),
      backgroundColor: c.withValues(alpha: .08),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

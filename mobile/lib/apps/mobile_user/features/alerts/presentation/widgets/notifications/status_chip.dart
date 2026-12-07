import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color c;
    IconData icon;
    String label = status;
    switch (status) {
      case 'resolved':
        c = Colors.green;
        icon = Icons.check_circle;
        label = 'Resolved';
        break;
      case 'active':
        c = Colors.red;
        icon = Icons.warning_amber_rounded;
        label = 'Active';
        break;
      default:
        c = Colors.orange;
        icon = Icons.hourglass_bottom;
        label = 'Pending';
    }
    return Chip(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      avatar: Icon(icon, size: 16, color: c),
      side: BorderSide(color: c.withValues(alpha: .3)),
      backgroundColor: c.withValues(alpha: .08),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

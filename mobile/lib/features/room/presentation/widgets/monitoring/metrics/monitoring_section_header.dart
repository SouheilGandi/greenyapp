import 'package:flutter/material.dart';

class MonitoringSectionHeader extends StatelessWidget {
  final String title;
  final int alerts;
  const MonitoringSectionHeader({
    super.key,
    required this.title,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
          ),
        ),
        const Spacer(),
        if (alerts > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.red.shade600,
              borderRadius: BorderRadius.circular(12),
            ),

            //TODO alerts counts should be deleted from the REST calls
            child: Text(
              '$alerts ALERT${alerts > 1 ? 'S' : ''}',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

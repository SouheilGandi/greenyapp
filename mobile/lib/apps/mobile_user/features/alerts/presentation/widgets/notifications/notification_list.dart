import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'notification_tile.dart';

class NotificationList extends StatelessWidget {
  final List<AlertDto> items;
  final void Function(AlertDto) onOpen;
  final void Function(AlertDto) onToggleSeen;

  const NotificationList({
    super.key,
    required this.items,
    required this.onOpen,
    required this.onToggleSeen,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 96),
          Icon(Icons.inbox_outlined, size: 56, color: Colors.grey),
          SizedBox(height: 12),
          Center(child: Text('No items match your filters')),
          SizedBox(height: 4),
          Center(
            child: Text(
              'Try widening the time range or selecting “All rooms”',
              style: TextStyle(color: Colors.black54),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final p = items[i];
        return NotificationTile(
          alert: p,
          onOpen: () => onOpen(p),
          onToggleSeen: () => onToggleSeen(p),
        );
      },
    );
  }
}

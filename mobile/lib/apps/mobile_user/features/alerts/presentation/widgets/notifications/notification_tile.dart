import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/status_chip.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/level_chip.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/sensor_utils.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_state.dart';

class NotificationTile extends StatelessWidget {
  final AlertDto alert;
  final VoidCallback onOpen;
  final VoidCallback onToggleSeen;

  const NotificationTile({
    super.key,
    required this.alert,
    required this.onOpen,
    required this.onToggleSeen,
  });

  @override
  Widget build(BuildContext context) {
    final critical = alert.level.toString().contains('critical');
    final accent = critical ? Colors.red : Colors.orange.shade800;

    // Use resolved date if present; else last breach; else created
    final refTime = alert.resolvedAt ?? alert.lastBreachAt;

    return Dismissible(
      key: ValueKey(
        'notif-${alert.roomId}-${alert.id}-${alert.updatedAt.millisecondsSinceEpoch}',
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onToggleSeen();
        return false; // don't actually dismiss
      },
      background: _swipeBg(context, Icons.visibility_off, 'Mark seen'),
      child: Material(
        color:
            alert.seen
                ? Colors.white
                : (alert.level.toString().contains('critical')
                    ? Colors.red.withValues(alpha: .06)
                    : Colors.orange.withValues(alpha: .06)),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            if (!alert.seen) onToggleSeen(); // auto-mark when opening
            onOpen();
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    alert.seen
                        ? Colors.grey.shade200
                        : accent.withValues(alpha: .25),
              ),
            ),
            child: Row(
              children: [
                // Colored side strip
                Container(
                  width: 6,
                  height: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          alert.seen
                              ? Colors.grey.shade200
                              : (alert.level.toString().contains('critical')
                                  ? Colors.red.withValues(alpha: .25)
                                  : Colors.orange.withValues(alpha: .25)),
                    ),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Unread dot
                            if (!alert.seen)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                  right: 6,
                                ),
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Text(
                                alert.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight:
                                      alert.seen
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                  fontSize: 15.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              timeAgoShort(refTime),
                              style: const TextStyle(
                                color: Colors.black45,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Meta chips row
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            LevelChip(critical: critical),
                            StatusChip(status: alert.status),
                            BlocBuilder<RoomBloc, RoomState>(
                              builder: (context, rbState) {
                                String label = alert.roomId; // fallback to id
                                if (rbState is RoomLoadSuccess) {
                                  for (final r in rbState.rooms) {
                                    try {
                                      final dynamic dr = r;
                                      final id = dr.roomId.toString();
                                      if (id == alert.roomId) {
                                        final name =
                                            (dr.name ?? id)?.toString();
                                        if (name != null && name.isNotEmpty) {
                                          label = name;
                                        }
                                        break;
                                      }
                                    } catch (_) {}
                                  }
                                }
                                return _roomChip(label);
                              },
                            ),
                            _sensorChip(prettySensorName(alert.sensorName)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeBg(BuildContext context, IconData icon, String label) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Icon(icon),
        ],
      ),
    );
  }

  Widget _roomChip(String roomId) => Chip(
    label: Text('Room: $roomId'),
    avatar: const Icon(Icons.home_outlined, size: 16),
    backgroundColor: Colors.grey.shade100,
    side: BorderSide(color: Colors.grey.shade300),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );

  Widget _sensorChip(String name) => Chip(
    label: Text(name),
    avatar: const Icon(Icons.sensors, size: 16),
    backgroundColor: Colors.grey.shade100,
    side: BorderSide(color: Colors.grey.shade300),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );
}

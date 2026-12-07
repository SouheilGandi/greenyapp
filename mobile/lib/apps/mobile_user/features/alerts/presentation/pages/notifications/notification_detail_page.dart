import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/animated_diff.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/status_chip.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/level_chip.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/sensor_utils.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_state.dart';

class NotificationDetailPage extends StatelessWidget {
  final AlertDto alert;
  const NotificationDetailPage({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final critical = alert.level.toString().contains('critical');
    final accent = critical ? Colors.red : Colors.orange.shade800;

    return Scaffold(
      appBar: customAppBar('Notification Details'),
      body: SafeArea(
        child: LayoutBuilder(
          builder:
              (_, c) => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: c.maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: accent.withValues(alpha: .1),
                            child: Icon(
                              Icons.notification_important,
                              color: accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              alert.message,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Chips
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          LevelChip(critical: critical),
                          StatusChip(status: alert.status),

                          // ✅ room name chip that updates when RoomBloc loads
                          BlocBuilder<RoomBloc, RoomState>(
                            builder: (context, rbState) {
                              final label = _roomLabelFromBloc(
                                rbState,
                                alert.roomId,
                              );
                              if (label == null || label.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return _chip(Icons.home_outlined, 'Room: $label');
                            },
                          ),

                          _chip(
                            Icons.sensors,
                            prettySensorName(alert.sensorName),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      _timelineCard(alert),
                      const SizedBox(height: 12),

                      // Progress towards threshold & values
                      AnimatedDiff(
                        measured: alert.measuredValue,
                        threshold: alert.thresholdValue,
                      ),
                      const SizedBox(height: 16),

                      _kvCard('Measured value', '${alert.measuredValue}'),
                      const SizedBox(height: 8),
                      _kvCard('Threshold', '${alert.thresholdValue}'),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );
  }

  String? _roomLabelFromBloc(RoomState state, String roomId) {
    if (roomId == 'unknown' || roomId.isEmpty) {
      return null;
    }
    if (state is RoomLoadSuccess) {
      for (final r in state.rooms) {
        try {
          final dynamic dr = r;
          final id = dr.roomId.toString();
          if (id == roomId) {
            final name = (dr.name ?? id)?.toString();
            return (name != null && name.isNotEmpty) ? name : id;
          }
        } catch (_) {
          // ignore malformed room objects
        }
      }
    }
    // fallback to id until names are available
    return roomId;
  }

  Widget _chip(IconData icon, String text) => Chip(
    avatar: Icon(icon, size: 16),
    label: Text(text),
    backgroundColor: Colors.grey.shade100,
    side: BorderSide(color: Colors.grey.shade300),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );

  Widget _kvCard(String k, String v) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(k, style: const TextStyle(color: Colors.black54)),
            const Spacer(),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _timelineCard(AlertDto a) {
    final whenCreated = fmtDateTime(a.createdAt);
    final whenFirst = fmtDateTime(a.firstDetectedAt);
    final whenLast = fmtDateTime(a.lastBreachAt);
    final whenResolved =
        a.resolvedAt != null ? fmtDateTime(a.resolvedAt!) : null;

    Widget row(IconData i, String title, String ts, {Color? c}) => Row(
      children: [
        Icon(i, size: 18, color: c ?? Colors.black54),
        const SizedBox(width: 10),
        Expanded(child: Text(title)),
        const SizedBox(width: 10),
        Text(ts, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Timeline',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            row(Icons.event, 'Created', whenCreated),
            const SizedBox(height: 6),
            row(Icons.timelapse, 'First detected', whenFirst),
            const SizedBox(height: 6),
            row(Icons.trending_up, 'Last breach', whenLast),
            if (whenResolved != null) ...[
              const SizedBox(height: 6),
              row(
                Icons.check_circle,
                'Resolved',
                whenResolved,
                c: Colors.green,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

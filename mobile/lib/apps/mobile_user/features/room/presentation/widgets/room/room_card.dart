import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/alert/warning_issues.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/room/status_operations.dart';
import 'package:intl/intl.dart';

//TODO fix the overflow when there are warning and critical badges
class RoomCard extends StatefulWidget {
  final Room room;
  final VoidCallback? onMenuTap;

  const RoomCard({super.key, required this.room, this.onMenuTap});

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard> {
  @override
  Widget build(BuildContext context) {
    final raw = widget.room.lastUpdated.trim();

    // Accept either "YYYY-MM-DD HH:mm:ss" or full ISO; otherwise null.
    DateTime? parsed;
    if (raw.isNotEmpty) {
      // If it's "YYYY-MM-DD HH:mm:ss", turn it into ISO "YYYY-MM-DDTHH:mm:ss"
      final candidate = raw.contains('T') ? raw : raw.replaceFirst(' ', 'T');
      parsed = DateTime.tryParse(candidate);
    }

    // If parsing failed or raw was empty, show a friendly placeholder and avoid exceptions.
    final formattedTime =
        parsed != null
            ? DateFormat('dd/MM/yyyy HH:mm:ss').format(parsed)
            : 'now'; // or 'Just now' if you prefer
    // Instead of using Card's built-in padding, we'll create our own custom card layout
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Title + Menu - with background color that spans the full width
            Container(
              color: AppColors.roomcardBackgroundColor,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.room.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      color: Colors.black,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/room_details_screen',
                        arguments: widget.room.roomId,
                      );
                    },
                  ),
                ],
              ),
            ),
            // Content area
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status badges
                  Row(
                    children: [
                      StatusOperations.connection(
                        isConnected: widget.room.connected,
                      ),
                      const SizedBox(width: 8),
                      StatusOperations.operation(mode: widget.room.mode),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Last updated,
                  Row(
                    children: [
                      Image.asset(AppAssets.lastUpdated, width: 8, height: 8),
                      const SizedBox(width: 5),
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  // Issues badges row
                  Row(
                    children: [
                      if (widget.room.criticalAlerts > 0) ...[
                        WarningIssues.critical(
                          count: widget.room.criticalAlerts,
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (widget.room.warnings > 0) ...[
                        WarningIssues.warning(count: widget.room.warnings),
                      ],
                      if (widget.room.warnings == 0 &&
                          widget.room.criticalAlerts == 0)
                        const Text(
                          'All clear',
                          style: TextStyle(color: AppColors.primaryColor),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//TODO overflowed by 4.0 pixels on the warnings and scritical issue badges if both are present

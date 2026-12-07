import 'package:flutter/material.dart';
import 'package:greenyapp/core/constants/app_colors.dart';
import 'package:greenyapp/core/constants/constants.dart';
import 'package:greenyapp/features/alerts/presentation/widgets/warning_issues.dart';
import 'package:greenyapp/features/room/data/models/room.dart';
import 'package:greenyapp/features/room/presentation/widgets/room/status_operations.dart';
import 'package:intl/intl.dart';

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
    // Parse lastUpdated string "YYYY-MM-DD HH:mm:ss"
    DateTime lastUpdated;
    try {
      final parts = widget.room.lastUpdated.split(' ');
      lastUpdated = DateTime.parse('${parts[0]}T${parts[1]}.000');
    } catch (_) {
      lastUpdated = DateTime.now();
    }
    final formattedTime = DateFormat('dd/MM/yyyy HH:mm:ss').format(lastUpdated);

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
                    icon: const Icon(Icons.more_vert, color: Colors.black),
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
                  //TODO alerts counts should be deleted from the REST calls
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

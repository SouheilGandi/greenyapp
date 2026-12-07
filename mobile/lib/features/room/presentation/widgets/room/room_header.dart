import 'package:flutter/material.dart';
import 'package:greenyapp/core/constants/constants.dart';
import 'package:greenyapp/features/room/data/models/room.dart';
import 'package:greenyapp/features/room/presentation/widgets/room/status_operations.dart';
import 'package:intl/intl.dart';

class RoomHeader extends StatelessWidget {
  final Room room;
  const RoomHeader({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final dt = parseLastUpdated(room.lastUpdated);
    final formatted = DateFormat('dd/MM/yyyy HH:mm:ss').format(dt);

    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Room title
          Text(
            room.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          //Status and Mode Indicators
          Row(
            children: [
              StatusOperations.connection(isConnected: room.connected),

              const SizedBox(width: 12),

              StatusOperations.operation(mode: room.mode),

              //const SizedBox(width: 3),
              Spacer(),
              //Warnings
              if (room.warnings > 0)
                Row(
                  children: [
                    Text(room.warnings.toString()),
                    Icon(
                      Icons.warning_amber,
                      color: const Color.fromARGB(255, 254, 132, 1),
                    ),
                  ],
                ),

              SizedBox(width: 2),
              //TODO alerts counts should be deleted from the REST calls

              //Critical alerts
              if (room.criticalAlerts > 0)
                Row(
                  children: [
                    Text(room.criticalAlerts.toString()),
                    Icon(
                      Icons.error_outline,
                      color: const Color.fromARGB(255, 208, 39, 39),
                    ),
                  ],
                ),
            ],
          ),

          const SizedBox(height: 8),

          //last updated
          Row(
            children: [
              Image.asset(AppAssets.lastUpdated, width: 8, height: 8),
              const SizedBox(width: 5),
              Text(
                formatted,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

DateTime parseLastUpdated(dynamic v) {
  // 0. nothing / null
  if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);

  // 1. unix-millis (int or digit-string)
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  if (v is String && RegExp(r'^\d+$').hasMatch(v)) {
    return DateTime.fromMillisecondsSinceEpoch(int.parse(v));
  }

  // 2. ISO-8601
  final iso = DateTime.tryParse(v.toString());
  if (iso != null) return iso;

  // 3. “yyyy-MM-dd HH:mm:ss”  – what your Python script writes
  try {
    return DateFormat('yyyy-MM-dd HH:mm:ss').parseStrict(v.toString());
  } catch (_) {}

  // 4. fallback (old dd/MM/yyyy)
  try {
    return DateFormat('dd/MM/yyyy HH:mm:ss').parseStrict(v.toString());
  } catch (_) {}

  // 5. give up
  return DateTime.fromMillisecondsSinceEpoch(0);
}

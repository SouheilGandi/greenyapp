import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/room/status_operations.dart';
import 'package:intl/intl.dart';

class RoomHeader extends StatelessWidget {
  final Room room;
  const RoomHeader({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final dt = tryParseLastUpdated(room.lastUpdated);
    final formatted =
        dt != null ? DateFormat('dd/MM/yyyy HH:mm:ss').format(dt) : '—';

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

DateTime? tryParseLastUpdated(dynamic v) {
  // Nothing / empty
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty) return null;

  // 1) Numeric timestamps (seconds / millis / micros)
  //    - seconds ~ 10 digits (>= 1e9 and < 1e12)
  //    - millis  ~ 13 digits (>= 1e12 and < 1e15)
  //    - micros  ~ 16+ digits (>= 1e15)
  if (v is int || RegExp(r'^\d+$').hasMatch(s)) {
    final numVal = v is int ? v : int.tryParse(s);
    if (numVal != null) {
      int millis;
      if (numVal >= 1000000000000000) {
        // micros -> millis
        millis = (numVal / 1000).round();
      } else if (numVal >= 1000000000000) {
        // millis
        millis = numVal;
      } else if (numVal >= 1000000000) {
        // seconds -> millis
        millis = numVal * 1000;
      } else {
        // too small to be a sane epoch; bail
        return null;
      }
      // Guard against out-of-range (Dart supports years roughly +/- 271821)
      try {
        return DateTime.fromMillisecondsSinceEpoch(millis);
      } catch (_) {
        return null;
      }
    }
  }

  // 2) ISO-8601 (with or without timezone / milliseconds)
  //    DateTime.tryParse never throws; returns null if it can't parse.
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso;

  // 3) Known custom formats — try both, never throw
  // "yyyy-MM-dd HH:mm:ss"
  try {
    return DateFormat('yyyy-MM-dd HH:mm:ss').parseStrict(s);
  } catch (_) {}
  // "dd/MM/yyyy HH:mm:ss"
  try {
    return DateFormat('dd/MM/yyyy HH:mm:ss').parseStrict(s);
  } catch (_) {}

  // 4) Nothing worked
  return null;
}

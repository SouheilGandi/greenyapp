import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/monitoring.dart';
import 'package:greenyapp/shared/core/utils/sensor_ranges.dart';
import 'sensor_card.dart';

/// Builds a colourful grid for a list of sensor names.
class MetricTileGrid extends StatelessWidget {
  final Monitoring monitoring;
  final List<String> sensors;
  final List<Alert> alerts;

  const MetricTileGrid({
    super.key,
    required this.monitoring,
    required this.sensors,
    this.alerts = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (sensors.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'No sensors configured for this room yet.',
          style: TextStyle(color: Colors.black54),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: sensors.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.4,
      ),
      itemBuilder: (_, i) {
        final name = sensors[i];
        final double value = switch (name) {
          'air_temperature' => monitoring.airTemperature,
          'air_humidity' => monitoring.airHumidity,
          'air_co2' => monitoring.airCo2,
          'air_tvoc' => monitoring.airTvoc,
          'water_ph' => monitoring.waterPh,
          'water_ec' => monitoring.waterEc,
          'water_temperature' => monitoring.waterTemperature,
          'water_tds' => monitoring.waterTds,
          'water_level' => monitoring.waterLevel,
          _ => 0,
        };

        // Simple colour palette: pick two steps from Material palette
        final Color start = switch (name) {
          //With opacity to make it more subtle
          // Air
          'air_temperature' => const Color.fromARGB(
            255,
            214,
            195,
            189,
          ).withValues(alpha: 0.5),
          'air_humidity' => const Color.fromARGB(
            255,
            195,
            206,
            215,
          ).withValues(alpha: 0.5),
          'air_co2' => const Color.fromARGB(
            255,
            209,
            209,
            209,
          ).withValues(alpha: 0.5),
          'air_tvoc' => const Color.fromARGB(
            255,
            215,
            203,
            217,
          ).withValues(alpha: 0.5),

          // Water
          'water_temperature' => const Color.fromARGB(255, 221, 215, 207),
          'water_ph' => const Color.fromARGB(255, 190, 201, 200),
          'water_ec' => const Color.fromARGB(255, 174, 196, 199),
          'water_tds' => const Color.fromARGB(255, 183, 189, 222),
          'water_level' => const Color.fromARGB(255, 178, 198, 214),

          _ => Colors.grey.shade400,
        };

        final Color end = switch (name) {
          // Air
          'air_temperature' => Colors.deepOrange.shade700.withValues(
            alpha: 0.5,
          ),
          'air_humidity' => Colors.blue.shade700.withValues(alpha: 0.5),
          'air_co2' => Colors.green.shade700.withValues(alpha: 0.5),
          'air_tvoc' => Colors.deepPurple.shade700.withValues(alpha: 0.5),

          // Water
          'water_temperature' => Colors.deepOrange.shade800.withValues(
            alpha: 0.5,
          ),
          'water_ph' => Colors.teal.shade700.withValues(alpha: 0.5),
          'water_ec' => Colors.cyan.shade700.withValues(alpha: 0.5),
          'water_tds' => Colors.indigo.shade700.withValues(alpha: 0.5),
          'water_level' => Colors.blue.shade900.withValues(alpha: 0.5),

          _ => Colors.grey.shade600,
        };

        return SensorCard(
          key: ValueKey(
            '$name-$value',
          ), // 1️⃣ forces rebuild when value changes
          title: SensorRanges.nameFor(name),
          value: value,
          unit: SensorRanges.unitFor(name),
          iconPath: SensorRanges.iconFor(name),
          gradientStart: start,
          gradientEnd: end,
        );
      },
    );
  }
}

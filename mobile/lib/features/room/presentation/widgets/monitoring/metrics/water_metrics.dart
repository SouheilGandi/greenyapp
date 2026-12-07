// water_metrics.dart
import 'package:flutter/material.dart';
import 'package:greenyapp/features/room/data/models/monitoring.dart';
import 'metric_tile.dart';

class WaterMetrics extends StatelessWidget {
  final Monitoring monitoring;
  const WaterMetrics({super.key, required this.monitoring});

  @override
  Widget build(BuildContext context) {
    return MetricTileGrid(
      monitoring: monitoring,
      sensors: const [
        'water_ph',
        'water_ec',
        'water_temperature',
        'water_tds',
        'water_level',
      ],
    );
  }
}

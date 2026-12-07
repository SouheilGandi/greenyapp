// climate_metrics.dart
import 'package:flutter/material.dart';
import 'package:greenyapp/features/room/data/models/monitoring.dart';
import 'metric_tile.dart';

class ClimateMetrics extends StatelessWidget {
  final Monitoring monitoring;
  const ClimateMetrics({super.key, required this.monitoring});

  @override
  Widget build(BuildContext context) {
    return MetricTileGrid(
      monitoring: monitoring,
      sensors: const ['air_temperature', 'air_humidity', 'air_co2', 'air_tvoc'],
    );
  }
}

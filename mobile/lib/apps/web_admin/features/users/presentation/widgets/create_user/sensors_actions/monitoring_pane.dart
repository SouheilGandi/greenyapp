import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/tile_card.dart';

class MonitoringPane extends StatelessWidget {
  final Map<String, List<String>> sensorGroups;
  final Map<String, String> labels;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  const MonitoringPane({
    super.key,
    required this.sensorGroups,
    required this.labels,
    required this.selected,
    required this.onToggle,
  });
  static IconData sensorIcon(String id) {
    switch (id) {
      case 'air_temperature':
      case 'water_temperature':
        return Icons.thermostat;
      case 'air_humidity':
        return Icons.water_drop_outlined;
      case 'air_co2':
        return Icons.co2_outlined;
      case 'air_tvoc':
        return Icons.blur_on_outlined;
      case 'water_ph':
        return Icons.science_outlined;
      case 'water_ec':
        return Icons.bolt_outlined;
      case 'water_tds':
        return Icons.grain_outlined;
      case 'water_level':
        return Icons.sensors;
      default:
        return Icons.sensors_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in sensorGroups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8, top: 10),
            child: Text(
              entry.key,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children:
                entry.value.map((id) {
                  final isOn = selected.contains(id);
                  return TileCard(
                    title: labels[id] ?? id,
                    icon: sensorIcon(id),
                    selected: isOn,
                    onTap: () => onToggle(id),
                    accent: scheme.primary,
                  );
                }).toList(),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/tile_card.dart';

class ActionPane extends StatelessWidget {
  final List<String> actions;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  const ActionPane({
    super.key,
    required this.actions,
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
    final groups = <String, List<String>>{
      'Irrigation': ['waterflow'],
      'Nutrients': ['nutrientA', 'nutrientB'],
      'pH Control': ['phDown'],
    };

    String label(String id) {
      switch (id) {
        case 'waterflow':
          return 'Water Flow';
        case 'nutrientA':
          return 'Nutrient A';
        case 'nutrientB':
          return 'Nutrient B';
        case 'phDown':
          return 'pH Down';
        default:
          return id;
      }
    }

    IconData actionIcon(String id) {
      switch (id) {
        case 'waterflow':
          return Icons.water_outlined;
        case 'nutrientA':
          return Icons.biotech_outlined;
        case 'nutrientB':
          return Icons.biotech;
        case 'phDown':
          return Icons.arrow_downward_rounded;
        default:
          return Icons.tune_outlined;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8, top: 10),
            child: Text(e.key, style: Theme.of(context).textTheme.titleLarge),
          ),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children:
                e.value.map((id) {
                  final isOn = selected.contains(id);
                  return TileCard(
                    title: label(id),
                    icon: actionIcon(id),
                    selected: isOn,
                    onTap: () => onToggle(id),
                    accent: scheme.tertiary,
                  );
                }).toList(),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

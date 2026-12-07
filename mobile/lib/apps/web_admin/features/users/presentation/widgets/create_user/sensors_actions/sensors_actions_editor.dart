import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/action_pane.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/divider_label.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/monitoring_pane.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/room_selector.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/widgets/create_user/sensors_actions/selected_preview.dart';

class SensorsActionsEditor extends StatefulWidget {
  final int roomCount;
  final void Function(
    Map<int, List<String>> sensors,
    Map<int, List<String>> actions,
  )
  onChanged;

  final Map<int, List<String>>? initialSensorsByIndex;
  final Map<int, List<String>>? initialActionsByIndex;

  const SensorsActionsEditor({
    super.key,
    required this.roomCount,
    required this.onChanged,
    this.initialSensorsByIndex,
    this.initialActionsByIndex,
  });

  @override
  State<SensorsActionsEditor> createState() => _SensorsActionsEditorState();
}

class _SensorsActionsEditorState extends State<SensorsActionsEditor>
    with TickerProviderStateMixin {
  static const Map<String, String> _labels = {
    // Air
    'air_temperature': 'Temperature',
    'air_humidity': 'Humidity',
    'air_co2': 'CO₂',
    'air_tvoc': 'TVOC',
    // Water
    'water_ph': 'pH',
    'water_ec': 'EC',
    'water_temperature': 'Temperature',
    'water_tds': 'TDS',
    'water_level': 'Level',
  };

  static const Map<String, List<String>> _sensorGroups = {
    'Water': [
      'water_temperature',
      'water_ec',
      'water_level',
      'water_tds',
      'water_ph',
    ],
    'Air': ['air_temperature', 'air_humidity', 'air_co2', 'air_tvoc'],
  };

  static const List<String> _actions = [
    'waterflow',
    'nutrientA',
    'nutrientB',
    'phDown',
  ];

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

  static IconData _actionIcon(String id) {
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

  final Map<int, Set<String>> _sByIndex = {}; // sensors per room
  final Map<int, Set<String>> _aByIndex = {}; // actions per room
  bool _seeded = false;
  int _room = 0; // current room (dropdown)
  int _tab = 0; // 0: Monitoring, 1: Actions

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeSeed();
  }

  @override
  void didUpdateWidget(oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSensorsByIndex != widget.initialSensorsByIndex ||
        oldWidget.initialActionsByIndex != widget.initialActionsByIndex ||
        oldWidget.roomCount != widget.roomCount) {
      _seeded = false;
      _maybeSeed();
    }
  }

  void _maybeSeed() {
    if (_seeded) return;
    for (var i = 0; i < widget.roomCount; i++) {
      final s = widget.initialSensorsByIndex?[i] ?? const <String>[];
      final a = widget.initialActionsByIndex?[i] ?? const <String>[];
      _sByIndex[i] = s.toSet();
      _aByIndex[i] = a.toSet();
    }
    _seeded = true;
  }

  void _ensureRoom(int i) {
    _sByIndex.putIfAbsent(i, () => <String>{});
    _aByIndex.putIfAbsent(i, () => <String>{});
  }

  void _emit() {
    widget.onChanged(
      _sByIndex.map((k, v) => MapEntry(k, v.toList())),
      _aByIndex.map((k, v) => MapEntry(k, v.toList())),
    );
  }

  void _toggleSensor(String id) {
    _ensureRoom(_room);
    final set = _sByIndex[_room]!;
    set.contains(id) ? set.remove(id) : set.add(id);
    setState(_emit);
  }

  void _toggleAction(String id) {
    _ensureRoom(_room);
    final set = _aByIndex[_room]!;
    set.contains(id) ? set.remove(id) : set.add(id);
    setState(_emit);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    _ensureRoom(_room);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Gradient header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withValues(alpha: 0.08),
                scheme.primary.withValues(alpha: 0.03),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.primary.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.primary.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.settings_input_component_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sensors & Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Configure what each room can monitor and control',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Room selector
              RoomSelector(
                count: widget.roomCount,
                value: _room,
                onChanged: (i) => setState(() => _room = i),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 20),

        // Card container
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Tabs with gradient accent for selected tab
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TabButton(
                        label: 'Monitoring',
                        icon: Icons.remove_red_eye_outlined,
                        isSelected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                      const SizedBox(width: 8),
                      _TabButton(
                        label: 'Actions',
                        icon: Icons.tune_outlined,
                        isSelected: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_tab == 0)
                MonitoringPane(
                  sensorGroups: _sensorGroups,
                  labels: _labels,
                  selected: _sByIndex[_room]!,
                  onToggle: _toggleSensor,
                )
              else
                ActionPane(
                  actions: _actions,
                  selected: _aByIndex[_room]!,
                  onToggle: _toggleAction,
                ),

              const SizedBox(height: 16),
              const DividerLabel(text: 'This is what the user is seeing'),
              const SizedBox(height: 16),

              // Selected tiles (live preview)
              SelectedPreview(
                isActions: _tab == 1,
                items: _tab == 0 ? _sByIndex[_room]! : _aByIndex[_room]!,
                labelOf: (id) => _labels[id] ?? id,
                iconOf: (id) => _tab == 0 ? sensorIcon(id) : _actionIcon(id),
                onRemove:
                    (id) => _tab == 0 ? _toggleSensor(id) : _toggleAction(id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Modern tab button with gradient accent
class _TabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  scheme.primary,
                  scheme.primary.withValues(alpha: 0.85),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(10),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : scheme.onSurface,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : scheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:greenyapp/utils/sensor_ranges.dart';

class SensorPickerField extends StatelessWidget {
  const SensorPickerField({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.available,
  });

  final String selected;
  final List<String> available;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final display = SensorRanges.nameFor(selected);
    final icon = SensorRanges.iconFor(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sensor', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _openSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                Image.asset(icon, width: 24, height: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    display,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.expand_more),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _Sheet(options: available, selected: selected),
    );

    if (picked != null) onChanged(picked);
  }
}

/// bottom-sheet content
class _Sheet extends StatelessWidget {
  const _Sheet({required this.options, required this.selected});

  final List<String> options;
  final String selected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      itemCount: options.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final sensor = options[i];
        final icon = SensorRanges.iconFor(sensor);
        final name = SensorRanges.nameFor(sensor);
        final chosen = sensor == selected;

        return ListTile(
          leading: Image.asset(icon, width: 28, height: 28),
          title: Text(name),
          trailing:
              chosen
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
          onTap: () => Navigator.pop(context, sensor),
        );
      },
    );
  }
}

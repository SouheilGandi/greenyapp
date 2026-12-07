import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart'
    as thresh;
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/bloc/threshold_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/bloc/threshold_event.dart';
import 'package:greenyapp/shared/core/utils/sensor_ranges.dart';
import 'threshold_chip.dart';

class ThresholdCard extends StatelessWidget {
  const ThresholdCard({super.key, required this.roomId, required this.t});

  final String roomId;
  final thresh.Threshold t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = SensorRanges.nameFor(t.sensorName);
    final unit = SensorRanges.unitFor(t.sensorName);
    final icon = SensorRanges.iconFor(t.sensorName);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          // icon column
          Padding(
            padding: const EdgeInsets.all(12),
            child: Image.asset(icon, width: 40, height: 40),
          ),

          // main column
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(display, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),

                  // chips row
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (t.warningMin != null && t.warningMax != null)
                        ThresholdChip(
                          label: 'Warn',
                          rangeText:
                              '${_format(t.warningMin!)}–${_format(t.warningMax!)} $unit',
                          color: Colors.orange,
                        ),
                      if (t.criticalMin != null && t.criticalMax != null)
                        ThresholdChip(
                          label: 'Crit',
                          rangeText:
                              '${_format(t.criticalMin!)}–${_format(t.criticalMax!)} $unit',
                          color: Colors.red,
                        )
                      else if (t.criticalMin != null)
                        ThresholdChip(
                          label: 'Crit',
                          rangeText: '≤${_format(t.criticalMin!)} $unit',
                          color: Colors.red,
                        )
                      else if (t.criticalMax != null)
                        ThresholdChip(
                          label: 'Crit',
                          rangeText: '≥${_format(t.criticalMax!)} $unit',
                          color: Colors.red,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // delete icon
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }

  String _format(num v) {
    // strip trailing .0 for ints
    return v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);
  }

  void _confirmDelete(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder:
          (_) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  'Delete “${SensorRanges.nameFor(t.sensorName)}” threshold?',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This action cannot be undone.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // buttons row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context), // close sheet
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context); // close sheet first
                          _deleteWithUndo(context); // call helper below
                        },
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  /// Performs deletion immediately and offers UNDO via SnackBar.
  void _deleteWithUndo(BuildContext context) {
    final bloc = context.read<ThresholdBloc>(); //  capture while alive

    bloc.add(ThresholdDeleted(roomId, t.id)); // optimistic delete

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Deleted ${SensorRanges.nameFor(t.sensorName)} threshold',
          ),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              // use captured bloc, not widget context
              bloc.add(ThresholdSubmitted(roomId, t));
            },
          ),
        ),
      );
  }
}

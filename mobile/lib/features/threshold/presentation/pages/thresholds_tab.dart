import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/di/service_locator.dart';
import 'package:greenyapp/utils/sensor_ranges.dart';
import 'package:greenyapp/features/threshold/presentation/bloc/threshold_bloc.dart';
import 'package:greenyapp/features/threshold/presentation/bloc/threshold_event.dart';
import 'package:greenyapp/features/threshold/presentation/bloc/threshold_state.dart';
import 'package:greenyapp/features/threshold/presentation/widgets/threshold_card.dart';
import 'package:greenyapp/features/threshold/presentation/widgets/add_threshold_dialog.dart';
import 'package:greenyapp/features/threshold/data/models/threshold.dart'
    as thresh;

class ThresholdsTabWidget extends StatelessWidget {
  const ThresholdsTabWidget({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThresholdBloc>()..add(ThresholdsStarted(roomId)),
      child: BlocBuilder<ThresholdBloc, ThresholdState>(
        builder:
            (_, state) => switch (state) {
              ThresholdLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              ThresholdError(:final message) => Center(child: Text(message)),
              ThresholdLoaded(:final thresholds) => _ListView(
                roomId: roomId,
                thresholds: thresholds,
              ),
              _ => const SizedBox(),
            },
      ),
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.roomId, required this.thresholds});
  final String roomId;
  final List<thresh.Threshold> thresholds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✔️ 1. add a little bottom padding so the last card is visible
      body:
          thresholds.isEmpty
              ? const Center(child: Text('No thresholds yet'))
              : ListView.builder(
                padding: const EdgeInsets.only(
                  bottom: 96,
                ), // 96 = bar height + margin
                itemCount: thresholds.length,
                itemBuilder:
                    (_, i) => ThresholdCard(roomId: roomId, t: thresholds[i]),
              ),

      // ✔️ 2. bottom action bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            // ❶ Add / Update
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add / Update'),
                onPressed: () async {
                  final threshold = await showDialog<thresh.Threshold>(
                    context: context,
                    builder:
                        (_) => AddThresholdDialog(
                          availableSensors: SensorRanges.ranges.keys.toList(),
                        ),
                  );
                  if (threshold != null && context.mounted) {
                    context.read<ThresholdBloc>().add(
                      ThresholdSubmitted(roomId, threshold),
                    );
                  }
                },
              ),
            ),

            const SizedBox(width: 12),

            // ❷ Delete-all
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.delete_sweep),
                label: const Text('Delete all'),
                onPressed: () => _confirmDeleteAll(context, thresholds),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAll(
    BuildContext context,
    List<thresh.Threshold> currentList, // ← capture pre-delete list for undo
  ) {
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
                  'Delete all thresholds?',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This will remove thresholds for every sensor in this room.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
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
                          Navigator.pop(context); // close sheet
                          _deleteAllWithUndo(context, currentList);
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

  void _deleteAllWithUndo(
    BuildContext context,
    List<thresh.Threshold> oldList,
  ) {
    final bloc = context.read<ThresholdBloc>();

    // Optimistically clear list
    bloc.add(ThresholdDeleteAllPressed(roomId));

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Deleted all thresholds'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              // Re-insert each old threshold (simple loop)
              for (final t in oldList) {
                bloc.add(ThresholdSubmitted(roomId, t));
              }
            },
          ),
        ),
      );
  }
}

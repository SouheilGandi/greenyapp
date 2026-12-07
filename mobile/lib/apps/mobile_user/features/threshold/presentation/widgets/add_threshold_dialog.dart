import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/widgets/sensor_picker.dart';
import 'package:greenyapp/shared/core/utils/sensor_ranges.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart'
    as thresh;
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/widgets/range_slider_field.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import 'package:greenyapp/shared/core/utils/show_snackbar.dart';

enum ThresholdType { warning, critical, both }

class AddThresholdDialog extends StatefulWidget {
  const AddThresholdDialog({super.key, required this.availableSensors});
  final List<String> availableSensors; // filtered list from room.visibleSensors

  @override
  State<AddThresholdDialog> createState() => _AddThresholdDialogState();
}

class _AddThresholdDialogState extends State<AddThresholdDialog> {
  String? selectedSensor; // nullable for empty case
  late SfRangeValues warningRange;
  late SfRangeValues criticalRange;
  ThresholdType selectedType = ThresholdType.both;

  @override
  void initState() {
    super.initState();
    if (widget.availableSensors.isNotEmpty) {
      selectedSensor = widget.availableSensors.first;
      _resetRanges();
    } else {
      selectedSensor = null;
      warningRange = const SfRangeValues(0.0, 0.0);
      criticalRange = const SfRangeValues(0.0, 0.0);
    }
  }

  void _resetRanges() {
    final sensor = selectedSensor;
    if (sensor == null) return;
    final sr = SensorRanges.forSensor(sensor);
    final size = (sr.end - sr.start).toDouble();
    warningRange = SfRangeValues(sr.start + size * .2, sr.end - size * .2);
    criticalRange = SfRangeValues(sr.start + size * .1, sr.end - size * .1);
  }

  void _onSave() {
    if (selectedSensor == null) {
      Navigator.pop(context); // nothing to save
      return;
    }

    if (selectedType != ThresholdType.critical &&
        warningRange.start >= warningRange.end) {
      showSnack('Warning min must be ≤ max');
      return;
    }
    if (selectedType != ThresholdType.warning &&
        criticalRange.start >= criticalRange.end) {
      showSnack('Critical min must be ≤ max');
      return;
    }

    final thr = thresh.Threshold(
      id: '',
      sensorName: selectedSensor!,
      warningMin:
          selectedType != ThresholdType.critical ? warningRange.start : null,
      warningMax:
          selectedType != ThresholdType.critical ? warningRange.end : null,
      criticalMin:
          selectedType != ThresholdType.warning ? criticalRange.start : null,
      criticalMax:
          selectedType != ThresholdType.warning ? criticalRange.end : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    Navigator.pop(context, thr);
    showSnack('Threshold successfully saved');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Empty state — no sensors enabled for this room
    if (widget.availableSensors.isEmpty) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 40, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                'No sensors enabled for this room',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Ask the admin to enable sensors in the configuration before creating thresholds.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      );
    }

    final sr = SensorRanges.forSensor(selectedSensor!);
    final unit = SensorRanges.unitFor(selectedSensor!);
    final icon = SensorRanges.iconFor(selectedSensor!);
    final display = SensorRanges.nameFor(selectedSensor!);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 620),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              child: Row(
                children: [
                  Image.asset(icon, width: 36, height: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '$display Thresholds',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  children: [
                    // Sensor dropdown (only enabled sensors)
                    SensorPickerField(
                      selected: selectedSensor!,
                      available: widget.availableSensors,
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          selectedSensor = v;
                          _resetRanges();
                        });
                      },
                    ),
                    const SizedBox(height: 24),

                    _radio('Warning Only', ThresholdType.warning),
                    _radio('Critical Only', ThresholdType.critical),
                    _radio('Both Warning & Critical', ThresholdType.both),
                    const SizedBox(height: 16),

                    if (selectedType != ThresholdType.critical)
                      RangeSliderField(
                        label: 'Warning Range ($unit)',
                        min: sr.start.toDouble(),
                        max: sr.end.toDouble(),
                        values: warningRange,
                        unit: unit,
                        activeColor: Colors.orange,
                        onChanged: (v) => setState(() => warningRange = v),
                      ),
                    if (selectedType != ThresholdType.critical)
                      const SizedBox(height: 16),

                    if (selectedType != ThresholdType.warning)
                      RangeSliderField(
                        label: 'Critical Range ($unit)',
                        min: sr.start.toDouble(),
                        max: sr.end.toDouble(),
                        values: criticalRange,
                        unit: unit,
                        activeColor: Colors.red,
                        onChanged: (v) => setState(() => criticalRange = v),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),

            // Actions
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _onSave,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _radio(String title, ThresholdType type) =>
      RadioListTile<ThresholdType>(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        value: type,
        groupValue: selectedType,
        onChanged: (v) => setState(() => selectedType = v!),
      );
}

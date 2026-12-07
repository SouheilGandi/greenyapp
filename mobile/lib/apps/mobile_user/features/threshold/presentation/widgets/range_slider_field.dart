import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

class RangeSliderField extends StatelessWidget {
  final String label;
  final double min, max;
  final SfRangeValues values;
  final bool readOnly;
  final String unit;
  final void Function(SfRangeValues)? onChanged;
  final Color? activeColor;

  const RangeSliderField({
    super.key,
    required this.label,
    required this.min,
    required this.max,
    required this.values,
    this.readOnly = false,
    this.onChanged,
    this.unit = '',
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        SfRangeSlider(
          min: min,
          max: max,
          values: values,
          showLabels: true,
          enableTooltip: !readOnly,
          stepSize: 1,
          activeColor: activeColor ?? Theme.of(context).primaryColor,
          tooltipTextFormatterCallback:
              (value, formatted) => '$formatted $unit',
          onChanged: readOnly ? null : onChanged,
        ),
        if (!readOnly)
          Text(
            'Range: ${values.start.toInt()} - ${values.end.toInt()} $unit',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

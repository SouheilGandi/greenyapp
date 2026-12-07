import 'package:flutter/material.dart';

class ThresholdChip extends StatelessWidget {
  const ThresholdChip({
    super.key,
    required this.label,
    required this.rangeText,
    required this.color,
  });

  final String label;
  final String rangeText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: color.withValues(alpha: .15),
      shape: StadiumBorder(side: BorderSide(color: color)),
      label: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
          children: [
            TextSpan(text: '$label: '),
            TextSpan(
              text: rangeText,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

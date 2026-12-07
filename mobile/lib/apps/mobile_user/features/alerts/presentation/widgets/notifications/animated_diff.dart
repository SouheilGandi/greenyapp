import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedDiff extends StatelessWidget {
  final num measured;
  final num threshold;
  const AnimatedDiff({
    super.key,
    required this.measured,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    final diff = measured - threshold;
    final positive = diff >= 0;
    final ratio = (threshold == 0) ? 1.0 : (measured / threshold).toDouble();
    final widthFactor = ratio.clamp(0.0, 1.0); // 100% fills the bar
    final over = ratio >= 1.0;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sensor value',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Measured'),
                    Text(
                      measured.toString(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Threshold'),
                    Text(
                      threshold.toString(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        positive
                            ? Colors.green.withValues(alpha: 0.08)
                            : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    positive
                        ? '+${diff.abs().toStringAsFixed(1)}'
                        : '-${diff.abs().toStringAsFixed(1)}',
                    style: TextStyle(
                      color: positive ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: widthFactor),
              duration: const Duration(milliseconds: 1200),
              builder: (ctx, val, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: val,
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: positive ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(ratio * 100).toStringAsFixed(0)}% of threshold'
                      '${over ? ' (exceeded)' : ''}',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  double roundToDecimals(double v, int n) {
    final p = math.pow(10, n).toDouble();
    return (v * p).round() / p;
  }
}

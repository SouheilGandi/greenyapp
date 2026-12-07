import 'package:flutter/material.dart';
import 'package:greenyapp/features/disease/data/models/disease_result.dart';

class DiagnosisCard extends StatelessWidget {
  final Decision decision;
  final String message;
  final int spotsCount;

  const DiagnosisCard({
    super.key,
    required this.decision,
    required this.message,
    required this.spotsCount,
  });

  @override
  Widget build(BuildContext context) {
    final confPct = (decision.confidence * 100).toStringAsFixed(0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            SizedBox(
              height: 86,
              width: 86,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: decision.confidence.clamp(0.0, 1.0),
                    strokeWidth: 8,
                    valueColor: AlwaysStoppedAnimation(
                      _severityColor(decision.confidence),
                    ),
                    backgroundColor: Colors.grey.shade200,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$confPct%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Confidence',
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    decision.diseaseName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _severityColor(decision.confidence),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (message.isNotEmpty)
                    Text(
                      message,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    'Detected spots: $spotsCount',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _severityColor(double confidence) {
    if (confidence >= 0.85) return Colors.red.shade600;
    if (confidence >= 0.6) return Colors.orange.shade600;
    return Colors.green.shade600;
  }
}

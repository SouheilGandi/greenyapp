import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/models/disease_result.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/widgets/result/confidence_indicator.dart';

class DiagnosisResultCard extends StatelessWidget {
  final Decision decision;
  final String message;

  const DiagnosisResultCard({
    super.key,
    required this.decision,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final confidence = decision.confidence;
    final severity = _getSeverity(confidence);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with gradient background
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  severity.color.withValues(alpha: 0.1),
                  severity.color.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Row(
              children: [
                // Circular Progress Indicator
                ConfidenceIndicator(
                  confidence: confidence,
                  color: severity.color,
                ),
                const SizedBox(width: 20),
                // Disease Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: severity.color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              severity.label,
                              style: TextStyle(
                                color: severity.color,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        decision.diseaseName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Message section
          if (message.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 18,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'DIAGNOSIS DETAILS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  _SeverityInfo _getSeverity(double confidence) {
    if (confidence >= 0.85) {
      return _SeverityInfo(
        label: 'HIGH SEVERITY',
        color: const Color(0xFFE53935),
      );
    } else if (confidence >= 0.6) {
      return _SeverityInfo(
        label: 'MEDIUM SEVERITY',
        color: const Color(0xFFFB8C00),
      );
    } else {
      return _SeverityInfo(
        label: 'LOW SEVERITY',
        color: const Color(0xFF43A047),
      );
    }
  }
}

/// Severity Info Model
class _SeverityInfo {
  final String label;
  final Color color;

  _SeverityInfo({required this.label, required this.color});
}

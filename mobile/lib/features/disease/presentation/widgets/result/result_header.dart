import 'package:flutter/material.dart';
import 'package:greenyapp/features/disease/data/models/disease_result.dart';

import '../../../../../core/constants/app_colors.dart';

class ResultHeader extends StatelessWidget {
  final String plantType;
  final Decision decision;

  const ResultHeader({
    super.key,
    required this.plantType,
    required this.decision,
  });

  @override
  Widget build(BuildContext context) {
    final confidencePct = (decision.confidence * 100).toStringAsFixed(2);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plantType.capitalize(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${decision.diseaseName} • $confidencePct% confidence',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            //TODO implement share functionality or download pdf
          },
          icon: const Icon(Icons.share_outlined),
        ),
      ],
    );
  }
}

// extension kept local: convenience for capitalization
extension StringExtension on String {
  String capitalize() =>
      "${isNotEmpty ? this[0].toUpperCase() : ''}${length > 1 ? substring(1) : ''}";
}

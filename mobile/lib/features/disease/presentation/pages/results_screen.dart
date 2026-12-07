import 'dart:io';

import 'package:flutter/material.dart';
import 'package:greenyapp/core/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/features/disease/data/models/disease_result.dart';
import 'package:greenyapp/features/disease/presentation/widgets/result/action_row_button.dart';
import 'package:greenyapp/features/disease/presentation/widgets/result/diagnosis_card.dart';
import 'package:greenyapp/features/disease/presentation/widgets/result/image_card.dart';
import 'package:greenyapp/features/disease/presentation/widgets/result/result_header.dart';

/// ResultsScreen: lightweight page - composes the header, image card, diagnosis, actions.
class ResultsScreen extends StatelessWidget {
  final String plantType; // plant name shown in header
  final File image; // single image file to display
  final DiseaseResult result; // model containing decision + per-image results

  const ResultsScreen({
    super.key,
    required this.plantType,
    required this.image,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    // Scaffold + safe layout
    return Scaffold(
      appBar: customAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            children: [
              // Header: plant name + simple summary
              ResultHeader(plantType: plantType, decision: result.decision),

              const SizedBox(height: 16),

              // Expanded so image card grows and uses most of the screen
              Expanded(
                child: ImageCard(
                  image: image,
                  results: result.results,
                  decision: result.decision,
                ),
              ),

              const SizedBox(height: 12),

              // Diagnosis summary below image
              DiagnosisCard(
                decision: result.decision,
                message: result.message,
                spotsCount: result.results.length,
              ),

              const SizedBox(height: 12),

              // Actions: retake, done
              ActionRow(
                onRetake: () => Navigator.pop(context),
                onDone:
                    () => Navigator.of(
                      context,
                    ).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

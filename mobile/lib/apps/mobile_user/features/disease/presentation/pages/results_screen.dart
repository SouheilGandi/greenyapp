import 'dart:io';

import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/models/disease_result.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/widgets/result/modern_action_button.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/widgets/result/diagnosis_card.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/widgets/result/image_card.dart';

class ResultsScreen extends StatelessWidget {
  final String plantType;
  final File image;
  final DiseaseResult result;

  const ResultsScreen({
    super.key,
    required this.plantType,
    required this.image,
    required this.result,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Modern SliverAppBar with gradient
          //TODO the return button should be a home icon and sends you to home page not back
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            pinned: true,
            elevation: 10,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withValues(alpha: 0.8),
                    ],
                  ),
                ),
              ),
              title: Text(
                plantType.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white),
                onPressed: () {
                  // TODO: Implement share functionality // downloand pdf report
                },
              ),
            ],
          ),

          // Main content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Enhanced Image Card with Analysis
                  ImageCard(
                    image: image,
                    results: result.results,
                    decision: result.decision,
                  ),

                  const SizedBox(height: 50),

                  // Diagnosis Result Card
                  DiagnosisResultCard(
                    decision: result.decision,
                    message: result.message,
                  ),

                  const SizedBox(height: 60),

                  // Action Button
                  ModernActionButton(
                    onRetake:
                        () => Navigator.pushNamed(
                          context,
                          '/disease_detection',
                          arguments: plantType,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';
import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/apps/mobile_user/widgets/navigation/drawer/app_drawer.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/widgets/plantcard.dart';

class PlantSelection extends StatelessWidget {
  const PlantSelection({super.key});

  @override
  Widget build(BuildContext context) {
    final plants = [
      PlantCardData(
        name: 'tomato',
        displayedName: 'Tomato',
        imagePath: AppAssets.tomato,
        colorStart: Colors.red.shade400,
        colorEnd: Colors.red.shade700,
      ),
      PlantCardData(
        name: "lettuce",
        displayedName: 'Lettuce',
        imagePath: AppAssets.lettuce,
        colorStart: Colors.green.shade400,
        colorEnd: Colors.green.shade700,
      ),
      PlantCardData(
        name: 'basil',
        displayedName: 'Basil',
        imagePath: AppAssets.basil,
        colorStart: Colors.teal.shade400,
        colorEnd: Colors.teal.shade700,
      ),
      PlantCardData(
        name: 'strawberry',
        displayedName: 'Strawberry',
        imagePath: AppAssets.strawberry,
        colorStart: Colors.orange.shade400,
        colorEnd: Colors.orange.shade700,
      ),
    ];

    return Scaffold(
      appBar: customAppBar('Plant Type'),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Select your plant type",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                "We’ll help detect possible diseases using AI.",
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 40),

            // Grid of plant cards
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.85,
                children:
                    plants
                        .map(
                          (plant) => PlantCard(
                            data: plant,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/disease_detection',
                                arguments: plant.name,
                              );
                            },
                          ),
                        )
                        .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';
import '../../data/models/disease_result.dart';

abstract class DiseaseDetectionRepository {
  Future<void> selectPlant(String userId, String plantType);
  Future<void> uploadImages(List<File> images);
  Future<DiseaseResult> detectDisease();
}

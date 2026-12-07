import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../domain/repositories/disease_detection_repository.dart';
import '../datasources/disease_detection_remote_datasource.dart';
import '../models/disease_result.dart';

@LazySingleton(as: DiseaseDetectionRepository)
class DiseaseDetectionRepositoryImpl implements DiseaseDetectionRepository {
  final DiseaseDetectionRemoteDataSource _remoteDataSource;

  DiseaseDetectionRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> selectPlant(String userId, String plantType) async {
    try {
      await _remoteDataSource.selectPlant(userId, plantType);
    } on Exception {
      rethrow;
    }
  }

  @override
  Future<void> uploadImages(List<File> images) async {
    try {
      await _remoteDataSource.uploadImages(images);
    } on Exception {
      rethrow;
    }
  }

  @override
  Future<DiseaseResult> detectDisease() async {
    try {
      return await _remoteDataSource.detectDisease();
    } on Exception {
      rethrow;
    }
  }
}

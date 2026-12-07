import 'dart:io';

import 'package:dio/dio.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../models/disease_result.dart';

abstract class DiseaseDetectionRemoteDataSource {
  Future<void> selectPlant(String userId, String plantType);
  Future<void> uploadImages(List<File> images);
  Future<DiseaseResult> detectDisease();
}

@LazySingleton(as: DiseaseDetectionRemoteDataSource)
class DiseaseDetectionRemoteDataSourceImpl
    implements DiseaseDetectionRemoteDataSource {
  final DioClient _dio;
  final Uuid _uuid = Uuid();

  DiseaseDetectionRemoteDataSourceImpl(this._dio);

  @override
  Future<void> selectPlant(String userId, String plantType) async {
    try {
      await _dio.post(
        '/green-ai/select-plant',
        data: {'user_id': userId, 'plant_type': plantType},
      );
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to select plant');
    }
  }

  @override
  Future<void> uploadImages(List<File> images) async {
    try {
      final formData = FormData();
      for (var image in images) {
        final String filename = '${_uuid.v4()}.jpg';
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(image.path, filename: filename),
          ),
        );
      }
      final response = await _dio.post(
        '/green-ai/upload-images',
        data: formData,
      );
      if (!(response.data['success'] as bool? ?? false)) {
        throw Exception(response.data['message'] ?? 'Upload failed');
      }
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to upload images');
    }
  }

  @override
  Future<DiseaseResult> detectDisease() async {
    try {
      final response = await _dio.post('/green-ai/detect');
      if (!(response.data['success'] as bool? ?? false)) {
        throw Exception(response.data['message'] ?? 'Detection failed');
      }
      return DiseaseResult.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Failed to detect disease');
    }
  }
}

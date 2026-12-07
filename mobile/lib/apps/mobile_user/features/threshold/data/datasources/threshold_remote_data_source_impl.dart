import 'package:dio/dio.dart';
import 'package:greenyapp/shared/core/network/dio/dio_exceptions.dart';

import '../models/threshold.dart';

abstract class ThresholdRemoteDataSource {
  Future<Threshold> saveThreshold(String roomId, Threshold threshold);
  Future<List<Threshold>> fetchThresholds(String roomId);
  Future<void> deleteOneThreshold(String roomId, String thresholdId);
  Future<void> deleteAllThresholds(String roomId);
}

class ThresholdRemoteDataSourceImpl implements ThresholdRemoteDataSource {
  final Dio _dio;
  static String _room(String id) => '/thresholds/rooms/$id';
  ThresholdRemoteDataSourceImpl(this._dio);

  //Save new or update
  @override
  Future<Threshold> saveThreshold(String roomId, Threshold t) async {
    try {
      final res = await _dio.post(_room(roomId), data: t.toJson());
      return Threshold.fromJson(res.data['data']['threshold']);
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }

  @override
  Future<void> deleteAllThresholds(String roomId) async {
    try {
      await _dio.delete(_room(roomId));
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }

  @override
  Future<void> deleteOneThreshold(String roomId, String thresholdId) async {
    try {
      await _dio.delete('${_room(roomId)}/$thresholdId');
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }

  @override
  Future<List<Threshold>> fetchThresholds(String roomId) async {
    try {
      final res = await _dio.get(_room(roomId));
      final raw = res.data['data']['thresholds'] as List<dynamic>? ?? const [];
      return raw
          .map((e) => Threshold.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }
}

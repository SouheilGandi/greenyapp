import 'dart:async';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';
import 'package:greenyapp/shared/core/network/dio/dio_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert.dart';

class AlertRemoteDataSource {
  AlertRemoteDataSource(this._dio);

  final DioClient _dio;

  /// Fetches the resolved alerts history for a certain room.
  Future<List<Alert>> fetchAlertHistory(String roomId) async {
    try {
      final res = await _dio.get('/alerts/history/$roomId');
      return _mapAlerts(res, 'history');
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }

  /// Fetches the resolved alerts history across all rooms.
  Future<List<Alert>> fetchAllAlertsHistory() async {
    try {
      final res = await _dio.get('/alerts/history/all');
      return _mapAlerts(res, 'history');
    } on DioException catch (e) {
      throw DioExceptions.fromDioError(e);
    }
  }

  // Maps the response to a list of Alert objects.
  List<Alert> _mapAlerts(Response<dynamic> res, String key) {
    final list = (res.data['data'][key] as List?) ?? <dynamic>[];
    return list
        .map((e) => Alert.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}

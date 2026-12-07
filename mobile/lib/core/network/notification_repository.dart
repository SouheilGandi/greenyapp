import 'package:greenyapp/core/network/dio_client.dart';

class NotificationRepository {
  final DioClient _dio;
  NotificationRepository(this._dio);

  Future<void> registerDevice(
    String token,
    String platform,
    String appVersion,
  ) async {
    await _dio.post(
      '/devices/register',
      data: {'token': token, 'platform': platform, 'appVersion': appVersion},
    );
  }

  Future<void> unregisterDevice(String token) async {
    await _dio.delete('/devices/$token');
  }
}

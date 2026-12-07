import 'package:dio/dio.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

class NotificationRepository {
  final DioClient dio;
  NotificationRepository(this.dio);

  Future<void> registerDevice(
    String token,
    String platform,
    String appVersion,
  ) async {
    await dio.post(
      '/devices/register',
      data: {'token': token, 'platform': platform, 'appVersion': appVersion},
      options: Options(headers: {"requiresToken": true}),
    );
  }

  Future<void> unregisterDevice(String token) async {
    await dio.delete(
      '/devices/$token',
      options: Options(headers: {"requiresToken": true}),
    );
  }
}

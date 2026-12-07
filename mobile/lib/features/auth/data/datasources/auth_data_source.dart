import 'package:dio/dio.dart';
import 'package:greenyapp/core/network/dio_client.dart';
import 'package:greenyapp/features/auth/data/models/user_model.dart';

abstract class AuthDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<void> logout(String refreshRowId);
  Future<Map<String, dynamic>> refreshTokens(
    String refreshToken,
    String refreshRowId,
  );
}

class AuthDataSourceImpl implements AuthDataSource {
  final DioClient _dio;

  AuthDataSourceImpl(this._dio);

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final Response res = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
        options: Options(headers: {'requiresToken': false}),
      );

      if (res.statusCode == 200 && res.data['success'] == true) {
        final d = res.data['data'] as Map<String, dynamic>?;

        if (d == null ||
            d['accessToken'] == null ||
            d['refreshToken'] == null ||
            d['refreshRowId'] == null ||
            d['user'] == null) {
          throw Exception(d?['message'] ?? 'Invalid login payload from server');
        }

        return {
          'user': User.fromJson(d['user']),
          'accessToken': d['accessToken'] as String,
          'refreshToken': d['refreshToken'] as String,
          'refreshRowId': d['refreshRowId'] as String,
          'firebaseToken': d['firebaseToken'] as String,
        };
      }

      throw Exception(res.data['message'] ?? 'Unknown login error');
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? e.message;
      throw Exception('Login failed: $msg');
    }
  }

  @override
  Future<Map<String, dynamic>> refreshTokens(
    String refreshToken,
    String refreshRowId,
  ) async {
    final Response res = await _dio.post(
      '/auth/refresh-token',
      data: {'refreshToken': refreshToken, 'refreshRowId': refreshRowId},
      options: Options(headers: {'requiresToken': false}),
    );
    final body = Map<String, dynamic>.from(res.data);
    if (body['success'] == true && body['data'] != null) {
      return Map<String, dynamic>.from(body['data']);
    }

    throw Exception(res.data['message'] ?? 'Unknown refresh error');
  }

  @override
  Future<void> logout(String refreshRowId) async {
    try {
      await _dio.post('/auth/logout', data: {'refreshRowId': refreshRowId});
    } on DioException catch (e) {
      // Log but swallow – local logout should still proceed
      final msg = e.response?.data?['message'] ?? e.message;
      print('Server logout error: $msg');
    }
  }
}

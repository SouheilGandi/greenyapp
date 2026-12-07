import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';
import 'package:greenyapp/shared/auth/data/models/user_model.dart';
import 'package:path/path.dart' as p;

//TODO the admins accounts shouldn't be able to login from the mobile app - only from the web admin app
abstract class AuthDataSource {
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    bool stayLoggedIn = false,
  });
  Future<void> logout([String? refreshRowId]);
  Future<Map<String, dynamic>> refreshTokens({
    String? refreshToken,
    String? refreshRowId,
  });
  Future<void> requestPasswordReset(String email);
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });
  Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? imagePath,
    void Function(int, int)? onSendProgress,
  });
}

class AuthDataSourceImpl implements AuthDataSource {
  final DioClient _dio;

  AuthDataSourceImpl(this._dio);

  @override
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    bool stayLoggedIn = false,
  }) async {
    try {
      final Response res = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
          'stayLoggedIn': stayLoggedIn,
        },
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
  Future<Map<String, dynamic>> refreshTokens({
    String? refreshToken,
    String? refreshRowId,
  }) async {
    final res = await _dio.post(
      '/auth/refresh-token',
      data:
          kIsWeb
              ? null
              : {'refreshToken': refreshToken, 'refreshRowId': refreshRowId},
      options: Options(headers: {'requiresToken': false}),
    );
    final body = Map<String, dynamic>.from(res.data);
    if (body['success'] == true && body['data'] != null) {
      return Map<String, dynamic>.from(body['data']);
    }

    throw Exception(res.data['message'] ?? 'Unknown refresh error');
  }

  @override
  Future<void> logout([String? refreshRowId]) async {
    try {
      final data =
          (kIsWeb || refreshRowId == null)
              ? null
              : {'refreshRowId': refreshRowId};
      await _dio.post('/auth/logout', data: data);
    } on DioException catch (e) {
      // Log but swallow – local logout should still proceed
      final msg = e.response?.data?['message'] ?? e.message;
      print('Server logout error: $msg');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      final Response res = await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
        options: Options(headers: {'requiresToken': false}),
      );

      if (res.statusCode != 200 || res.data['success'] != true) {
        throw Exception(res.data['message'] ?? 'Failed to request reset');
      }
      return;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? e.message;
      throw Exception('Request reset failed: $msg');
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final Response res = await _dio.post(
        '/auth/reset-password',
        data: {'email': email, 'otp': otp, 'password': newPassword},
        options: Options(headers: {'requiresToken': false}),
      );

      if (res.statusCode != 200 || res.data['success'] != true) {
        throw Exception(res.data['message'] ?? 'Failed to reset password');
      }
      return;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? e.message;
      throw Exception('Reset password failed: $msg');
    }
  }

  @override
  Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? imagePath,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final form = FormData();

      if (firstName != null) form.fields.add(MapEntry('firstName', firstName));
      if (lastName != null) form.fields.add(MapEntry('lastName', lastName));
      if (phoneNumber != null) {
        form.fields.add(MapEntry('phoneNumber', phoneNumber));
      }

      if (imagePath != null && imagePath.isNotEmpty) {
        final fileName = p.basename(imagePath);
        form.files.add(
          MapEntry(
            'image',
            await MultipartFile.fromFile(imagePath, filename: fileName),
          ),
        );
      }

      final Response res = await _dio.patch(
        '/users/me',
        data: form,
        onSendProgress:
            onSendProgress, // your DioClient.patch supports this param
      );

      final body = Map<String, dynamic>.from(res.data);
      if (body['success'] == true && body['data'] != null) {
        return Map<String, dynamic>.from(body['data']);
      }
      throw Exception(body['message'] ?? 'Update profile failed');
    } on DioException catch (e) {
      final msg = e.response?.data?['message'] ?? e.message;
      throw Exception('Update profile failed: $msg');
    }
  }
}

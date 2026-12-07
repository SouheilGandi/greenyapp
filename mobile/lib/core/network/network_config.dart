import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:greenyapp/core/constants/constants.dart';
import 'package:greenyapp/core/errors/failures.dart';

class NetworkConfig {
  static const String baseUrl = ApiConstants.baseUrl;
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;
}

class NetworkInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      print('🌐 REQUEST: ${options.method} ${options.path}');
      print('🌐 HEADERS: ${options.headers}');
      print('🌐 DATA: ${options.data}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      print(
        '✅ RESPONSE: ${response.statusCode} ${response.requestOptions.path}',
      );
      print('✅ DATA: ${response.data}');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      print('❌ ERROR: ${err.response?.statusCode} ${err.requestOptions.path}');
      print('❌ MESSAGE: ${err.message}');
    }
    super.onError(err, handler);
  }
}

class NetworkExceptionHandler {
  static Failure handleDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const NetworkFailure(message: 'Connection timeout');

      case DioExceptionType.connectionError:
        return const NetworkFailure(message: 'No internet connection');

      case DioExceptionType.badResponse:
        return ServerFailure(
          message: _extractErrorMessage(exception.response),
          statusCode: exception.response?.statusCode,
        );

      case DioExceptionType.cancel:
        return const NetworkFailure(message: 'Request cancelled');

      default:
        return NetworkFailure(message: exception.message ?? 'Unknown error');
    }
  }

  static String _extractErrorMessage(Response<dynamic>? response) {
    if (response?.data is Map<String, dynamic>) {
      final data = response!.data as Map<String, dynamic>;
      return data['message'] ?? data['error'] ?? 'Server error';
    }
    return 'Server error';
  }
}

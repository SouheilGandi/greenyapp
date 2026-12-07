import 'dart:async';
import 'package:dio/dio.dart';
import 'package:greenyapp/core/constants/secure_storage_keys.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:greenyapp/routes/app_router.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._store)
    : _tokenDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: _dio.options.connectTimeout,
          receiveTimeout: _dio.options.receiveTimeout,
        ),
      );

  final Dio _dio; // primary HTTP client
  final Dio _tokenDio; // lightweight client for /auth/refresh-token
  final TokenStore _store;

  /* ── single-flight refresh ─────────────────────────────────── */
  bool _refreshing = false;
  final List<_Pending> _queue = [];

  /* ───────────────────────────────────────────────────────────── */
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // if caller marks request "public", skip attaching auth header
    if (options.headers.remove('requiresToken') == false) {
      return handler.next(options);
    }
    if (_refreshing && options.path.endsWith('/auth/refresh-token')) {
      return handler.next(options);
    }
    final access = await _store.access;
    if (access == null) return handler.next(options);

    options.headers['Authorization'] = 'Bearer $access';

    // proactive refresh if token already expired on client clock
    if (!JwtDecoder.isExpired(access)) return handler.next(options);

    _queue.add(_Pending(options, handler));
    await _handleRefresh(); // will replay queued calls
  }

  /* ───────────────────────────────────────────────────────────── */
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // If we got a 401 from server, do same refresh logic
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.endsWith('/auth/refresh-token')) {
      _queue.add(_Pending(err.requestOptions, handler));
      await _handleRefresh();
      return;
    }
    // otherwise propagate
    handler.next(err);
  }

  /* ───────────────────────────────────────────────────────────── */
  Future<void> _handleRefresh() async {
    if (_refreshing) return;
    _refreshing = true;

    try {
      final newTokens = await _refreshTokens();
      await _store.save(
        access: newTokens.accessToken,
        refresh: newTokens.refreshToken,
        rowId: newTokens.refreshRowId,
      );

      // replay queued
      for (final p in _queue) {
        final newOptions = p.options.copyWith(
          headers: Map<String, dynamic>.from(p.options.headers),
          // keep path, method, data, etc. as is
        );

        newOptions.headers['Authorization'] = 'Bearer ${newTokens.accessToken}';
        _dio
            .fetch(p.options)
            .then(p.handler.resolve)
            .catchError((e) => p.handler.reject(e as DioException));
      }
    } catch (e) {
      // refresh failed → wipe session & reject queued
      await _store.clear();
      for (final p in _queue) {
        p.handler.reject(
          DioException(
            requestOptions: p.options,
            error: e,
            type: DioExceptionType.badResponse,
          ),
        );
      }
      AppRouter.navigateTo('/login');
    } finally {
      _queue.clear();
      _refreshing = false;
    }
  }

  /* ───────────────────────────────────────────────────────────── */
  Future<_TokenPayload> _refreshTokens() async {
    final refresh = await _store.refresh;
    final rowId = await _store.rowId;

    if (refresh == null || rowId == null) {
      throw Exception('Missing refresh credentials');
    }

    final resp = await _tokenDio.post(
      '/auth/refresh-token',
      data: {'refreshToken': refresh, 'refreshRowId': rowId},
      options: Options(headers: {'requiresToken': false}),
    );
    final body = Map<String, dynamic>.from(resp.data);
    if (body['success'] == true && body['data'] != null) {
      return _TokenPayload.fromJson(Map<String, dynamic>.from(body['data']));
    }
    throw Exception(body['message'] ?? 'Refresh-token failure');
  }
}

/* small helper for queued calls */
class _Pending {
  final RequestOptions options;
  final dynamic
  handler; // can be RequestInterceptorHandler or ErrorInterceptorHandler
  _Pending(this.options, this.handler);
}

/* DTO for refresh response */
class _TokenPayload {
  final String accessToken;
  final String refreshToken;
  final String refreshRowId;
  _TokenPayload({
    required this.accessToken,
    required this.refreshToken,
    required this.refreshRowId,
  });
  factory _TokenPayload.fromJson(Map<String, dynamic> j) => _TokenPayload(
    accessToken: j['accessToken'] as String,
    refreshToken: j['refreshToken'] as String,
    refreshRowId: j['refreshRowId'] as String,
  );
}

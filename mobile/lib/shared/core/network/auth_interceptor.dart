import 'dart:async';
import 'package:greenyapp/shared/core/network/browser_adapters/browser_adapter_stub.dart'
    if (dart.library.html) 'package:greenyapp/shared/core/network/browser_adapters/browser_adapter_web.dart'
    as webad;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:greenyapp/shared/core/constants/secure_storage_keys.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._store)
    : _tokenDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: _dio.options.connectTimeout,
          receiveTimeout: _dio.options.receiveTimeout,
        ),
      ) {
    webad.attachBrowserAdapterIfWeb(_tokenDio);
  }

  final Dio _dio; // primary HTTP client
  final Dio _tokenDio; // lightweight client for /auth/refresh-token
  final TokenStore _store;

  /* ── single-flight refresh ─────────────────────────────────── */
  bool _refreshing = false;
  final List<_Pending> _queue = [];

  //Classify if refresh is definetely invalid
  bool _isDefinitiveInvalidRefresh(Object e) {
    if (e is DioException) {
      final code = e.response?.statusCode;
      final data = e.response?.data;
      final msg =
          (data is Map<String, dynamic>)
              ? (data['message']?.toString().toLowerCase() ?? '')
              : '';
      if (code == 400 || code == 401) {
        return msg.contains('invalid refresh') ||
            msg.contains('refresh token required') ||
            msg.contains('unknown refresh') ||
            msg.contains('revoked');
      }
    }
    return false;
  }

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
    final hadAuth = err.requestOptions.headers['Authorization'] != null;
    final isRefresh = err.requestOptions.path.endsWith('/auth/refresh-token');
    if (err.response?.statusCode == 401 && hadAuth && !isRefresh) {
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
        );

        newOptions.headers['Authorization'] = 'Bearer ${newTokens.accessToken}';
        _dio
            .fetch(newOptions)
            .then(p.handler.resolve)
            .catchError((e) => p.handler.reject(e as DioException));
      }
    } catch (e) {
      // Decide if it's fatal (invalid refresh) or transient (network/5xx).
      final fatal = _isDefinitiveInvalidRefresh(e);
      if (fatal) {
        // wipe session & navigate to login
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
      } else {
        // transient error: DO NOT clear tokens; just fail these queued calls
        for (final p in _queue) {
          p.handler.reject(
            DioException(
              requestOptions: p.options,
              error: e,
              type: e is DioException ? e.type : DioExceptionType.unknown,
            ),
          );
        }
      }
    } finally {
      _queue.clear();
      _refreshing = false;
    }
  }

  /* ───────────────────────────────────────────────────────────── */
  Future<_TokenPayload> _refreshTokens() async {
    Response resp;
    if (kIsWeb) {
      resp = await _tokenDio.post(
        '/auth/refresh-token',
        options: Options(headers: {'requiresToken': false}),
      );
    } else {
      final refresh = await _store.refresh;
      final rowId = await _store.rowId;

      if (refresh == null || rowId == null) {
        final ro = RequestOptions(path: '/auth/refresh-token');
        throw DioException(
          requestOptions: ro,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: ro,
            statusCode: 401,
            data: {'message': 'Refresh token required'},
          ),
        );
      }

      resp = await _tokenDio.post(
        '/auth/refresh-token',
        data: {'refreshToken': refresh, 'refreshRowId': rowId},
        options: Options(headers: {'requiresToken': false}),
      );
    }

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

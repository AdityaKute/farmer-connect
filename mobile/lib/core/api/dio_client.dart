import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_config.dart';
import 'api_error.dart';
import 'token_storage.dart';

typedef SessionExpiredCallback = void Function();

/// Centralized Dio HTTP client with auth headers, token refresh on 401,
/// and transient idempotent retry.
class DioClient {
  DioClient._({Dio? customDio}) {
    _dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: const {'Content-Type': 'application/json'},
          ),
        );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.instance.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          final req = err.requestOptions;
          // 1. Try one silent token refresh on 401 for non-auth endpoints.
          if (err.response?.statusCode == 401 &&
              req.extra['retried_auth'] != true &&
              !req.path.contains('/api/auth/refresh') &&
              !req.path.contains('/api/auth/otp/')) {
            final refreshed = await _tryRefreshToken();
            if (refreshed != null) {
              req.extra['retried_auth'] = true;
              req.headers['Authorization'] = 'Bearer $refreshed';
              try {
                final retryRes = await _dio.fetch<dynamic>(req);
                return handler.resolve(retryRes);
              } on DioException catch (retryErr) {
                return handler.next(retryErr);
              }
            } else {
              await TokenStorage.instance.clear();
              onSessionExpired?.call();
            }
          }

          // 2. Bounded transient retry for safe GET requests (max 2 attempts).
          final attempt = (req.extra['retry_count'] as int?) ?? 0;
          final isSafeGet = req.method.toUpperCase() == 'GET';
          final isTransient = err.type == DioExceptionType.connectionTimeout ||
              err.type == DioExceptionType.receiveTimeout ||
              err.type == DioExceptionType.connectionError ||
              (err.response?.statusCode != null &&
                  err.response!.statusCode! >= 502 &&
                  err.response!.statusCode! <= 504);

          if (isSafeGet && isTransient && attempt < 2 && !(req.cancelToken?.isCancelled ?? false)) {
            req.extra['retry_count'] = attempt + 1;
            await Future<void>.delayed(Duration(milliseconds: 250 * (attempt + 1)));
            if (req.cancelToken?.isCancelled ?? false) {
              return handler.next(err);
            }
            try {
              final retryRes = await _dio.fetch<dynamic>(req);
              return handler.resolve(retryRes);
            } on DioException catch (retryErr) {
              return handler.next(retryErr);
            }
          }

          handler.next(err);
        },
      ),
    );
  }

  static final DioClient instance = DioClient._();

  @visibleForTesting
  factory DioClient.forTest(Dio dio) => DioClient._(customDio: dio);

  late final Dio _dio;
  Dio get dio => _dio;

  SessionExpiredCallback? onSessionExpired;
  Future<String?>? _inFlightRefresh;

  Future<String?> _tryRefreshToken() {
    if (_inFlightRefresh != null) return _inFlightRefresh!;
    final future = _performRefresh();
    _inFlightRefresh = future;
    future.whenComplete(() {
      if (_inFlightRefresh == future) _inFlightRefresh = null;
    });
    return future;
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await TokenStorage.instance.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final res = await Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: const {'Content-Type': 'application/json'},
        ),
      ).post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final token = res.data?['token']?.toString();
      if (token != null && token.isNotEmpty) {
        await TokenStorage.instance.saveTokens(accessToken: token);
        return token;
      }
    } catch (_) {}
    return null;
  }

  /// Helper wrapping Dio calls cleanly with [ApiError].
  Future<T> guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}

/// Paginated response envelope matching Rust backend `{items, page, page_size, total}`.
class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => items.length + ((page - 1) * pageSize) < total;
}

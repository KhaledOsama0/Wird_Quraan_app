import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Configured [Dio] HTTP client with timeouts, transient retry, and debug-only logging.
class DioClient {
  DioClient({
    Dio? dio,
    int maxRetries = 2,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 350),
      Duration(milliseconds: 800),
    ],
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 15),
                headers: const {
                  'Accept': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      _RetryInterceptor(
        dio: _dio,
        maxRetries: maxRetries,
        retryDelays: retryDelays,
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          requestHeader: false,
          responseHeader: false,
          error: true,
        ),
      );
    }
  }

  final Dio _dio;

  Dio get raw => _dio;

  Future<Response<dynamic>> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _dio.get<dynamic>(
      url,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }
}

class _RetryInterceptor extends Interceptor {
  _RetryInterceptor({
    required this.dio,
    required this.maxRetries,
    required this.retryDelays,
  });

  final Dio dio;
  final int maxRetries;
  final List<Duration> retryDelays;

  static const _retryAttemptKey = 'ward_retry_attempt';

  bool _isTransient(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    final status = err.response?.statusCode;
    return status == 502 || status == 503 || status == 504;
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[_retryAttemptKey] as int?) ?? 0;
    if (attempt >= maxRetries || !_isTransient(err)) {
      handler.next(err);
      return;
    }

    final delay = attempt < retryDelays.length
        ? retryDelays[attempt]
        : retryDelays.last;
    await Future<void>.delayed(delay);

    final options = err.requestOptions;
    options.extra[_retryAttemptKey] = attempt + 1;

    try {
      final response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    }
  }
}

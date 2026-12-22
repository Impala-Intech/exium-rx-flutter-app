import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';

/// Renews the access token when a request fails with a 401, then sends that
/// request once more.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this._dio, required this._refreshDio});

  static const _retriedKey = 'auth_retried';

  // A 401 from these is an answer, not an expired access token
  static const _skippedPaths = {
    ApiUrls.login,
    ApiUrls.logout,
    ApiUrls.refreshToken,
  };

  final Dio _dio;
  final Dio _refreshDio;
  final _sessionExpired = StreamController<void>.broadcast();

  // Shared by the requests that fail at the same time
  Future<void>? _refreshing;

  /// Emits when the refresh token is rejected and the user must log in again.
  Stream<void> get onSessionExpired => _sessionExpired.stream;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != HttpStatus.unauthorized ||
        _skippedPaths.contains(options.path) ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    try {
      await (_refreshing ??= _refresh());

      options.extra[_retriedKey] = true;
      // CookieManager adds the renewed cookie
      options.headers.remove(HttpHeaders.cookieHeader);
      // A FormData can be sent only once
      if (options.data case final FormData data) options.data = data.clone();
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  Future<void> _refresh() async {
    try {
      await _refreshDio.post<dynamic>(ApiUrls.refreshToken);
    } on DioException catch (error) {
      // Being offline doesn't end the session
      if (error.response?.statusCode == HttpStatus.unauthorized) {
        _sessionExpired.add(null);
      }
      rethrow;
    } finally {
      _refreshing = null;
    }
  }
}

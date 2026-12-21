import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/network/auth_interceptor.dart';

class ApiClient {
  ApiClient({required this._cookieJar, String? baseUrl})
    : _baseUrl = baseUrl ?? ApiUrls.baseURL {
    dio = _createDio();
    // Refreshing uses its own Dio, so it can't trigger another refresh
    authInterceptor = AuthInterceptor(dio: dio, refreshDio: _createDio());
    dio.interceptors.add(authInterceptor);
  }

  final CookieJar _cookieJar;
  final String _baseUrl;

  late final Dio dio;
  late final AuthInterceptor authInterceptor;

  Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        headers: {"Content-Type": "application/json"},
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    // The API sends the tokens only as cookies
    dio.interceptors.add(CookieManager(_cookieJar));
    return dio;
  }
}

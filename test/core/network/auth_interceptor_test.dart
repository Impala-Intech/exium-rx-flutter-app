import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// A small stand-in for the API that uses the same cookies.
class FakeApi {
  late final HttpServer _server;
  bool refreshAllowed = true;
  int refreshes = 0;
  int brandCalls = 0;
  int _version = 0;

  String get url => 'http://localhost:${_server.port}';

  Future<void> start() async {
    _server = await HttpServer.bind('localhost', 0);
    _server.listen(_handle);
  }

  Future<void> stop() => _server.close(force: true);

  // The old access token stops working, as if it expired
  void expireAccess() => _version++;

  Future<void> _handle(HttpRequest request) async {
    final cookies = {for (final c in request.cookies) c.name: c.value};
    final response = request.response;
    var status = 200;

    switch (request.uri.path) {
      case ApiUrls.login:
        _setCookie(response, 'access_token', 'access$_version', '/');
        _setCookie(response, 'refresh_token', 'refresh', '/api/v1/auth');
      case ApiUrls.refreshToken:
        refreshes++;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (refreshAllowed && cookies['refresh_token'] == 'refresh') {
          _setCookie(response, 'access_token', 'access$_version', '/');
        } else {
          status = 401;
        }
      default:
        brandCalls++;
        if (cookies['access_token'] != 'access$_version') status = 401;
    }

    response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode({'success': status == 200}));
    await response.close();
  }

  void _setCookie(
    HttpResponse response,
    String name,
    String value,
    String path,
  ) {
    response.headers.add(
      'set-cookie',
      '$name=$value; Max-Age=300; Path=$path; HttpOnly; SameSite=Lax',
    );
  }
}

void main() {
  late FakeApi api;
  late ApiClient client;
  late int expirations;

  setUp(() async {
    api = FakeApi();
    await api.start();
    client = ApiClient(cookieJar: CookieJar(), baseUrl: api.url);
    expirations = 0;
    client.authInterceptor.onSessionExpired.listen((_) => expirations++);
    await client.dio.post<dynamic>(ApiUrls.login);
  });

  tearDown(() => api.stop());

  test('sends the login cookie', () async {
    final response = await client.dio.get<dynamic>('/api/v1/brand');

    expect(response.statusCode, 200);
    expect(api.refreshes, 0);
  });

  test('refreshes once for requests that fail together', () async {
    api.expireAccess();

    final responses = await Future.wait([
      for (var i = 0; i < 3; i++) client.dio.get<dynamic>('/api/v1/brand'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(api.refreshes, 1);
    expect(expirations, 0);
  });

  test('reports an expired session without retrying the request', () async {
    api
      ..expireAccess()
      ..refreshAllowed = false;

    await expectLater(
      client.dio.get<dynamic>('/api/v1/brand'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    await pumpEventQueue();

    expect(api.brandCalls, 1);
    expect(expirations, 1);
  });
}

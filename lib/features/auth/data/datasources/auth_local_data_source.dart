import 'package:cookie_jar/cookie_jar.dart';
import 'package:exium_rx_app/core/error/expections.dart';

abstract class AuthLocalDataSource {
  /// Deletes the saved token cookies.
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._cookieJar);

  final CookieJar _cookieJar;

  @override
  Future<void> clearSession() async {
    try {
      await _cookieJar.deleteAll();
    } catch (_) {
      throw const CacheException("Couldn't clear the saved session");
    }
  }
}

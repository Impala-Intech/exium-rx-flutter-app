import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiUrls {
  // 10.0.2.2 is the host computer, seen from the Android emulator
  static String get baseURL => dotenv.env['API_URL'] ?? 'http://10.0.2.2:3001';

  // Relative to baseURL, which ApiClient sets on Dio
  static const login = '/api/v1/auth/user/login';
  static const logout = '/api/v1/auth/user/logout';
  static const resetPassword = '/api/v1/auth/user/reset-password';
  static const profile = '/api/v1/auth/user/profile';
  static const profileImage = '/api/v1/auth/user/image';
  static const refreshToken = '/api/v1/auth/token/refresh';
  static const doctor = '/api/v1/doctor';
  static const doctorRx = '/api/v1/doctor-rx';

  /// Reviews several prescriptions at once.
  static const doctorRxStatus = '/api/v1/doctor-rx/status';
  static const monthlyRx = '/api/v1/doctor-rx/monthly';
  static const monthReport = '/api/v1/doctor-rx/month-report';
  static const colleagueReport = '/api/v1/doctor-rx/colleague-report';
  static const colleagues = '/api/v1/user/colleagues';

  /// The app's GitHub releases, newest first. Each carries the APK that
  /// updates the app. The API caches them: phones that asked GitHub
  /// themselves shared its limit of 60 calls an hour per IP.
  static const appReleases = '/api/v1/app/releases';
}

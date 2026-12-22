class ServerException implements Exception {
  final String message;

  const ServerException([this.message = "Server error occurred"]);

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;

  const CacheException([this.message = 'Cache error occurred']);
}

class InvalidCredentialException implements Exception {
  final String message;

  const InvalidCredentialException([
    this.message = 'Invalid username or password',
  ]);
}

class NetworkException implements Exception {
  final String message;

  const NetworkException([
    this.message = "Can't reach the server. Check your connection",
  ]);
}

class SessionExpiredException implements Exception {
  final String message;

  const SessionExpiredException([
    this.message = 'Your session has expired. Log in again',
  ]);
}

/// The user stopped a download.
class DownloadCancelledException implements Exception {
  const DownloadCancelledException();
}

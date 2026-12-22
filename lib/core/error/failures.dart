import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error occurred']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache error occurred']);
}

class InvalidCredentialFailure extends Failure {
  const InvalidCredentialFailure([
    super.message = 'Invalid username or password',
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = "Data is not found!"]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = "Can't reach the server. Check your connection",
  ]);
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([
    super.message = 'Your session has expired. Log in again',
  ]);
}

class DownloadCancelledFailure extends Failure {
  const DownloadCancelledFailure([super.message = 'The download was stopped']);
}

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/error/expections.dart';

/// Turns a Dio error into an app exception with the message the API sent.
Exception mapDioException(DioException error) {
  final response = error.response;
  if (response == null) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const NetworkException(),
      _ => const ServerException(),
    };
  }

  if (response.statusCode == HttpStatus.unauthorized) {
    return const SessionExpiredException();
  }

  final body = response.data;
  final message = body is Map ? body['message'] : null;
  return message is String ? ServerException(message) : const ServerException();
}

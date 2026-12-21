import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String username, required String password});

  Future<UserModel> refreshSession();

  Future<void> resetPassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiUrls.login,
        data: {'username': username, 'password': password},
      );
      return _userOf(response);
    } on DioException catch (error) {
      if (error.response?.statusCode == HttpStatus.unauthorized) {
        throw const InvalidCredentialException();
      }
      throw mapDioException(error);
    }
  }

  @override
  Future<UserModel> refreshSession() async {
    try {
      return _userOf(
        await _dio.post<Map<String, dynamic>>(ApiUrls.refreshToken),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<void> resetPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post<dynamic>(
        ApiUrls.resetPassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<dynamic>(ApiUrls.logout);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  // Both endpoints answer with { data: { user } }
  UserModel _userOf(Response<Map<String, dynamic>> response) {
    try {
      final data = response.data!['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on TypeError {
      throw const ServerException('Unexpected response from the server');
    }
  }
}

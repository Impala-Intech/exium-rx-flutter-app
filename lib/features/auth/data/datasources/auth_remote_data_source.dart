import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:exium_rx_app/core/constants/api_urls.dart';
import 'package:exium_rx_app/core/error/expections.dart';
import 'package:exium_rx_app/core/utils/image_type.dart';
import 'package:exium_rx_app/core/network/dio_error_mapper.dart';
import 'package:exium_rx_app/features/auth/data/models/user_model.dart';
import 'package:exium_rx_app/features/auth/domain/usecases/update_profile.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String username, required String password});

  Future<UserModel> refreshSession();

  Future<void> resetPassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Replaces the user's name, designation, email and mobile.
  Future<UserModel> updateProfile(ProfileInput input);

  /// The user's photo. Fails with a 404 [ServerException] when there is none.
  Future<Uint8List> getProfileImage();

  /// Replaces the user's photo with a PNG, JPEG or WEBP image.
  Future<UserModel> uploadProfileImage(Uint8List bytes);

  Future<UserModel> removeProfileImage();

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
  Future<UserModel> updateProfile(ProfileInput input) async {
    try {
      return _userOf(
        await _dio.put<Map<String, dynamic>>(
          ApiUrls.profile,
          data: {
            'full_name': input.fullName,
            'designation': input.designation,
            'email': input.email,
            'mobile': input.mobile,
          },
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<Uint8List> getProfileImage() async {
    try {
      final response = await _dio.get<List<int>>(
        ApiUrls.profileImage,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data!);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<UserModel> uploadProfileImage(Uint8List bytes) async {
    final type = imageTypeOf(bytes);
    if (type == null) {
      throw const ServerException('Choose a PNG, JPG or WEBP image');
    }
    try {
      return _userOf(
        await _dio.put<Map<String, dynamic>>(
          ApiUrls.profileImage,
          data: FormData.fromMap({
            'image': MultipartFile.fromBytes(
              bytes,
              filename: 'photo.${type.extension}',
              contentType: DioMediaType('image', type.subtype),
            ),
          }),
          options: Options(
            contentType: 'multipart/form-data',
            sendTimeout: const Duration(seconds: 60),
          ),
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
  }

  @override
  Future<UserModel> removeProfileImage() async {
    try {
      return _userOf(
        await _dio.delete<Map<String, dynamic>>(ApiUrls.profileImage),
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

  // These endpoints answer with { data: { user } }
  UserModel _userOf(Response<Map<String, dynamic>> response) {
    try {
      final data = response.data!['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data['user'] as Map<String, dynamic>);
    } on TypeError {
      throw const ServerException('Unexpected response from the server');
    }
  }
}

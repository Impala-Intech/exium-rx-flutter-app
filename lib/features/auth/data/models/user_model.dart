import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.userId,
    required super.role,
    super.fullName,
    super.designation,
    super.areaName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final information = json['user_information'] as Map<String, dynamic>?;

    return UserModel(
      userId: json['user_id'] as String,
      role: json['role'] as String,
      fullName: information?['full_name'] as String?,
      designation: information?['designation'] as String?,
      areaName: information?['area_name'] as String?,
    );
  }
}

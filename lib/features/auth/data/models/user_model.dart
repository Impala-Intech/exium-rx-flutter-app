import 'package:exium_rx_app/features/auth/domain/entity/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.userId,
    required super.role,
    super.fullName,
    super.designation,
    super.areaName,
    super.email,
    super.mobile,
    super.imagePath,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final information = json['user_information'] as Map<String, dynamic>?;
    final image = json['user_image'] as Map<String, dynamic>?;

    return UserModel(
      userId: json['user_id'] as String,
      role: json['role'] as String,
      fullName: information?['full_name'] as String?,
      designation: information?['designation'] as String?,
      areaName: information?['area_name'] as String?,
      email: information?['email'] as String?,
      mobile: information?['mobile'] as String?,
      imagePath: image?['file_path'] as String?,
    );
  }
}

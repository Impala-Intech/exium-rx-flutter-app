import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String userId;
  final String role;
  // Null when the user has no user_information record
  final String? fullName;
  final String? designation;
  final String? areaName;
  final String? email;
  final String? mobile;

  /// Where the API keeps the user's photo; null when they have none. Changes
  /// with every new photo.
  final String? imagePath;

  const UserEntity({
    required this.userId,
    required this.role,
    this.fullName,
    this.designation,
    this.areaName,
    this.email,
    this.mobile,
    this.imagePath,
  });

  @override
  List<Object?> get props => [
    userId,
    role,
    fullName,
    designation,
    areaName,
    email,
    mobile,
    imagePath,
  ];
}

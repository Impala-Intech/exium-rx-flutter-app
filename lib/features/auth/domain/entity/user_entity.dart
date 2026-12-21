import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String userId;
  final String role;
  // Null when the user has no user_information record
  final String? fullName;
  final String? designation;
  final String? areaName;

  const UserEntity({
    required this.userId,
    required this.role,
    this.fullName,
    this.designation,
    this.areaName,
  });

  @override
  List<Object?> get props => [userId, role, fullName, designation, areaName];
}

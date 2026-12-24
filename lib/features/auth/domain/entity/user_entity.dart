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

  /// An mio has the tabs with the doctor list as home.
  bool get isMio => role == 'mio';

  /// An rm has the tabs too, with the Rx of their region as home.
  bool get isRm => role == 'rm';

  /// A zm has the tabs of an rm, but only views: they choose an rm, then one
  /// of their mios. Their area is their zone.
  bool get isZm => role == 'zm';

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

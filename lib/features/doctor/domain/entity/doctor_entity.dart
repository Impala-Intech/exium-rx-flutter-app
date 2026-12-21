import 'package:equatable/equatable.dart';

class DoctorEntity extends Equatable {
  final int id;
  final String masterId;
  final String childId;
  final String fullName;
  final String? degrees;
  final String? speciality;
  final String? chamber;
  final String? mobile;

  const DoctorEntity({
    required this.id,
    required this.masterId,
    required this.childId,
    required this.fullName,
    this.degrees,
    this.speciality,
    this.chamber,
    this.mobile,
  });

  @override
  List<Object?> get props => [
    id,
    masterId,
    childId,
    fullName,
    degrees,
    speciality,
    chamber,
    mobile,
  ];
}

class DoctorPage extends Equatable {
  final List<DoctorEntity> doctors;
  final bool hasNext;

  const DoctorPage({required this.doctors, required this.hasNext});

  @override
  List<Object?> get props => [doctors, hasNext];
}

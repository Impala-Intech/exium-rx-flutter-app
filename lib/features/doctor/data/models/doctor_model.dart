import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';

class DoctorModel extends DoctorEntity {
  const DoctorModel({
    required super.id,
    required super.masterId,
    required super.childId,
    required super.fullName,
    super.degrees,
    super.speciality,
    super.chamber,
    super.mobile,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) => DoctorModel(
    id: json['id'] as int,
    masterId: json['dr_master_id'] as String,
    childId: json['dr_child_id'] as String,
    fullName: json['full_name'] as String,
    degrees: json['degrees'] as String?,
    speciality: json['speciality'] as String?,
    chamber: json['chamber'] as String?,
    mobile: json['mobile'] as String?,
  );
}

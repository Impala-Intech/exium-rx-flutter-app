import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';

class RxModel extends RxEntity {
  const RxModel({
    required super.id,
    required super.doctorId,
    required super.doctorName,
    required super.quantity,
    required super.time,
    required super.status,
    super.brandId,
    super.brandName,
    super.addedBy,
  });

  factory RxModel.fromJson(Map<String, dynamic> json) => RxModel(
    id: json['id'] as int,
    doctorId: json['doctor_id'] as int,
    doctorName: (json['doctor'] as Map)['full_name'] as String,
    quantity: json['quantity'] as int,
    time: DateTime.parse(json['rx_date'] as String).toUtc(),
    // The column is nullable, and no status means not reviewed yet
    status: RxStatus.values.asNameMap()[json['status']] ?? RxStatus.pending,
    brandId: json['brand_id'] as int?,
    brandName: (json['brand'] as Map?)?['name'] as String?,
    addedBy: _nameOf(json['user'] as Map?),
  );

  static String? _nameOf(Map? user) {
    final information = user?['user_information'] as Map?;
    return information?['full_name'] as String? ?? user?['user_id'] as String?;
  }
}

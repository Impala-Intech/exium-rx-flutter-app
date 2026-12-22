import 'package:equatable/equatable.dart';

enum RxStatus {
  pending('Pending'),
  approved('Approved'),
  disapproved('Disapproved');

  const RxStatus(this.label);

  final String label;
}

class RxEntity extends Equatable {
  final int id;
  final int doctorId;
  final String doctorName;
  final int quantity;

  /// The exact time, in UTC.
  final DateTime time;
  final RxStatus status;
  final int? brandId;
  final String? brandName;

  /// The name of the user who added it, or their user ID when they have no
  /// name. Null when the API left it out.
  final String? addedBy;

  const RxEntity({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.quantity,
    required this.time,
    required this.status,
    this.brandId,
    this.brandName,
    this.addedBy,
  });

  /// The calendar date in Bangladesh, without a time.
  DateTime get date {
    // 6 hours ahead of UTC all year
    final local = time.add(const Duration(hours: 6));
    return DateTime(local.year, local.month, local.day);
  }

  /// The API refuses to change a prescription that is reviewed.
  bool get isEditable => status == RxStatus.pending;

  @override
  List<Object?> get props => [
    id,
    doctorId,
    doctorName,
    quantity,
    time,
    status,
    brandId,
    brandName,
    addedBy,
  ];
}

extension RxEntries on Iterable<RxEntity> {
  int get totalQuantity => fold(0, (total, rx) => total + rx.quantity);

  /// The part of [totalQuantity] that can't be changed any more.
  int get reviewedQuantity => where((rx) => !rx.isEditable).totalQuantity;
}

class RxPage extends Equatable {
  final List<RxEntity> entries;
  final bool hasNext;

  const RxPage({required this.entries, required this.hasNext});

  @override
  List<Object?> get props => [entries, hasNext];
}

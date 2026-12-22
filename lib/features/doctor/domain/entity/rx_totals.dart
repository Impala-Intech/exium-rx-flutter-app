import 'package:equatable/equatable.dart';

/// The total quantity of a month.
class MonthRx extends Equatable {
  /// The 1st of the month.
  final DateTime month;
  final int quantity;

  const MonthRx({required this.month, required this.quantity});

  @override
  List<Object?> get props => [month, quantity];
}

/// The total quantity of a doctor.
class DoctorRx extends Equatable {
  final int doctorId;
  final String doctorName;
  final int quantity;

  const DoctorRx({
    required this.doctorId,
    required this.doctorName,
    required this.quantity,
  });

  @override
  List<Object?> get props => [doctorId, doctorName, quantity];
}

class DoctorRxPage extends Equatable {
  final List<DoctorRx> doctors;
  final bool hasNext;

  const DoctorRxPage({required this.doctors, required this.hasNext});

  @override
  List<Object?> get props => [doctors, hasNext];
}

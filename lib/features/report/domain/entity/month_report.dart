import 'package:equatable/equatable.dart';

/// The Rx count of each doctor in a month, and in a month to compare with.
class MonthReport extends Equatable {
  /// The 1st of each month.
  final DateTime month;
  final DateTime? compareMonth;

  /// Of all doctors.
  final int quantity;

  /// Null when there is no month to compare with.
  final int? compareQuantity;

  /// Highest count first.
  final List<DoctorMonthRx> doctors;

  const MonthReport({
    required this.month,
    this.compareMonth,
    required this.quantity,
    this.compareQuantity,
    required this.doctors,
  });

  @override
  List<Object?> get props => [
    month,
    compareMonth,
    quantity,
    compareQuantity,
    doctors,
  ];
}

class DoctorMonthRx extends Equatable {
  final int doctorId;
  final String doctorName;
  final int quantity;

  /// Null when there is no month to compare with.
  final int? compareQuantity;

  const DoctorMonthRx({
    required this.doctorId,
    required this.doctorName,
    required this.quantity,
    this.compareQuantity,
  });

  @override
  List<Object?> get props => [doctorId, doctorName, quantity, compareQuantity];
}

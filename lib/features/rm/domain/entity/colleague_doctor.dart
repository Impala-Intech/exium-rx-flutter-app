import 'package:equatable/equatable.dart';

/// A doctor in a colleague report, with the total of the entries that match
/// the filter. 0 for a doctor without any.
class ColleagueDoctor extends Equatable {
  final int doctorId;
  final String doctorName;
  final String? masterId;
  final String? areaName;
  final int quantity;

  /// How many entries make up [quantity].
  final int entries;

  const ColleagueDoctor({
    required this.doctorId,
    required this.doctorName,
    this.masterId,
    this.areaName,
    required this.quantity,
    required this.entries,
  });

  @override
  List<Object?> get props => [
    doctorId,
    doctorName,
    masterId,
    areaName,
    quantity,
    entries,
  ];
}

class ColleagueDoctorsPage extends Equatable {
  final List<ColleagueDoctor> doctors;
  final bool hasNext;

  /// Of all pages.
  final int totalCount;

  const ColleagueDoctorsPage({
    required this.doctors,
    required this.hasNext,
    required this.totalCount,
  });

  @override
  List<Object?> get props => [doctors, hasNext, totalCount];
}

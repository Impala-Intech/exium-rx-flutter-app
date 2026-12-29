import 'package:equatable/equatable.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/rx_entity.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';

/// Which prescriptions of the region to show. The defaults show all of them.
class RegionRxFilter extends Equatable {
  /// Looks in the doctor's name and IDs, the brand and the user ID.
  final String search;
  final RxStatus? status;

  /// Calendar dates, both included.
  final DateTime? from;
  final DateTime? to;

  /// Whose entries. Null for everyone's.
  final ColleagueChoice? colleague;

  /// Null for all doctors.
  final DoctorEntity? doctor;

  const RegionRxFilter({
    this.search = '',
    this.status,
    this.from,
    this.to,
    this.colleague,
    this.doctor,
  });

  /// Whether the search, status and dates are all left out.
  bool get isEmpty => search.isEmpty && status == null && from == null;

  /// Whether all of the dates are today or in the 6 days before it.
  bool get isWithinLastWeek {
    final from = this.from;
    if (from == null) return false;
    final now = DateTime.now();
    return !from.isBefore(DateTime(now.year, now.month, now.day - 6));
  }

  RegionRxFilter withSearch(String search) => _copy(search: search);

  RegionRxFilter withStatus(RxStatus? status) => _copy(status: () => status);

  RegionRxFilter withDates(DateTime? from, DateTime? to) =>
      _copy(dates: () => (from, to));

  RegionRxFilter withColleague(ColleagueChoice colleague) =>
      _copy(colleague: colleague);

  RegionRxFilter withDoctor(DoctorEntity doctor) => _copy(doctor: doctor);

  // A function sets a value that may be null
  RegionRxFilter _copy({
    String? search,
    RxStatus? Function()? status,
    (DateTime?, DateTime?) Function()? dates,
    ColleagueChoice? colleague,
    DoctorEntity? doctor,
  }) {
    final (from, to) = dates?.call() ?? (this.from, this.to);
    return RegionRxFilter(
      search: search ?? this.search,
      status: status != null ? status() : this.status,
      from: from,
      to: to,
      colleague: colleague ?? this.colleague,
      doctor: doctor ?? this.doctor,
    );
  }

  @override
  List<Object?> get props => [search, status, from, to, colleague, doctor];
}

class RegionRxPage extends Equatable {
  final List<RxEntity> entries;
  final bool hasNext;

  /// Of all pages.
  final int totalCount;

  const RegionRxPage({
    required this.entries,
    required this.hasNext,
    required this.totalCount,
  });

  @override
  List<Object?> get props => [entries, hasNext, totalCount];
}

part of 'month_doctors_bloc.dart';

enum MonthDoctorsStatus { loading, loaded, failed }

class MonthDoctorsState extends Equatable {
  final MonthDoctorsStatus status;

  /// Why the doctors couldn't be loaded.
  final String? message;

  /// Highest count first. Kept while they are refreshed.
  final List<DoctorRx> doctors;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  const MonthDoctorsState({
    this.status = MonthDoctorsStatus.loading,
    this.message,
    this.doctors = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
  });

  /// [message] is cleared when it is left out.
  MonthDoctorsState copyWith({
    MonthDoctorsStatus? status,
    String? message,
    List<DoctorRx>? doctors,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
  }) => MonthDoctorsState(
    status: status ?? this.status,
    message: message,
    doctors: doctors ?? this.doctors,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
  );

  @override
  List<Object?> get props => [
    status,
    message,
    doctors,
    page,
    hasNext,
    nextPageFailed,
  ];
}

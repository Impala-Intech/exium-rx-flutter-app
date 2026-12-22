part of 'colleague_doctors_bloc.dart';

enum ColleagueDoctorsStatus { loading, loaded, failed }

class ColleagueDoctorsState extends Equatable {
  final ColleagueDoctorsStatus status;

  final RegionRxFilter filter;

  /// Why the doctors couldn't be loaded.
  final String? message;

  /// Kept while they are refreshed.
  final List<ColleagueDoctor> doctors;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  /// The doctors that match the filter, on all pages.
  final int totalCount;

  const ColleagueDoctorsState({
    this.status = ColleagueDoctorsStatus.loading,
    this.filter = const RegionRxFilter(),
    this.message,
    this.doctors = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
    this.totalCount = 0,
  });

  /// [message] is cleared when it is left out.
  ColleagueDoctorsState copyWith({
    ColleagueDoctorsStatus? status,
    String? message,
    List<ColleagueDoctor>? doctors,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
    int? totalCount,
  }) => ColleagueDoctorsState(
    status: status ?? this.status,
    filter: filter,
    message: message,
    doctors: doctors ?? this.doctors,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
    totalCount: totalCount ?? this.totalCount,
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    message,
    doctors,
    page,
    hasNext,
    nextPageFailed,
    totalCount,
  ];
}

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

  /// The entries of each status on all pages, whatever the status of the
  /// filter. Null while they load, and when the API leaves them out.
  final Map<RxStatus, int>? statusCounts;

  /// Today's counts of the chosen colleague, whatever the rest of the filter.
  /// Null while they load, and for all colleagues at once.
  final ColleagueToday? today;

  /// The ids of the doctors selected to approve together.
  final Set<int> selected;

  /// The ids of the doctors whose approval is being saved.
  final Set<int> approving;

  /// Cleared when it is left out of [copyWith].
  final RxReviewNotice? notice;

  const ColleagueDoctorsState({
    this.status = ColleagueDoctorsStatus.loading,
    this.filter = const RegionRxFilter(),
    this.message,
    this.doctors = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
    this.totalCount = 0,
    this.statusCounts,
    this.today,
    this.selected = const {},
    this.approving = const {},
    this.notice,
  });

  /// The doctors with entries to approve.
  Iterable<ColleagueDoctor> get selectable => doctors.where(canApprove);

  /// Whether the doctor has pending entries that aren't being approved yet.
  bool canApprove(ColleagueDoctor doctor) =>
      doctor.pending.isNotEmpty && !approving.contains(doctor.doctorId);

  /// [message] and [notice] are cleared when they are left out.
  ColleagueDoctorsState copyWith({
    ColleagueDoctorsStatus? status,
    String? message,
    List<ColleagueDoctor>? doctors,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
    int? totalCount,
    Map<RxStatus, int>? statusCounts,
    Set<int>? selected,
    Set<int>? approving,
    RxReviewNotice? notice,
  }) => ColleagueDoctorsState(
    status: status ?? this.status,
    filter: filter,
    message: message,
    doctors: doctors ?? this.doctors,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
    totalCount: totalCount ?? this.totalCount,
    statusCounts: statusCounts ?? this.statusCounts,
    today: today,
    selected: selected ?? this.selected,
    approving: approving ?? this.approving,
    notice: notice,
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
    statusCounts,
    today,
    selected,
    approving,
    notice,
  ];
}

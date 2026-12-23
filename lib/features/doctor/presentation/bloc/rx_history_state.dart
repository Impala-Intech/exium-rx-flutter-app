part of 'rx_history_bloc.dart';

enum RxHistoryStatus { loading, loaded, failed }

/// Which entries to show. Everything is null for all of them.
class RxHistoryFilter extends Equatable {
  final int? doctorId;

  /// Only to show it. Can be null when [doctorId] isn't.
  final DoctorEntity? doctor;

  /// Calendar dates, both included.
  final DateTime? from;
  final DateTime? to;

  const RxHistoryFilter({this.doctorId, this.doctor, this.from, this.to});

  RxHistoryFilter withDates(DateTime? from, DateTime? to) =>
      RxHistoryFilter(doctorId: doctorId, doctor: doctor, from: from, to: to);

  RxHistoryFilter withDoctor(DoctorEntity doctor) =>
      RxHistoryFilter(doctorId: doctorId, doctor: doctor, from: from, to: to);

  @override
  List<Object?> get props => [doctorId, doctor, from, to];
}

/// What came of a review, to show once. Compared by identity, so the same
/// message twice is shown twice.
class RxReviewNotice {
  const RxReviewNotice(this.message, {this.failed = false});

  final String message;
  final bool failed;
}

class RxHistoryState extends Equatable {
  final RxHistoryStatus status;

  final RxHistoryFilter filter;

  /// Why the entries couldn't be loaded.
  final String? message;

  /// Kept while they are refreshed.
  final List<RxEntity> entries;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  /// The ids of the pending entries that are selected to review together.
  final Set<int> selected;

  /// The ids of the entries whose review is being saved.
  final Set<int> reviewing;

  /// Cleared when it is left out of [copyWith].
  final RxReviewNotice? notice;

  const RxHistoryState({
    this.status = RxHistoryStatus.loading,
    this.filter = const RxHistoryFilter(),
    this.message,
    this.entries = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
    this.selected = const {},
    this.reviewing = const {},
    this.notice,
  });

  /// The entries that can be reviewed.
  Iterable<RxEntity> get selectable =>
      entries.where((rx) => rx.status == RxStatus.pending);

  /// [message] and [notice] are cleared when they are left out.
  RxHistoryState copyWith({
    RxHistoryStatus? status,
    RxHistoryFilter? filter,
    String? message,
    List<RxEntity>? entries,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
    Set<int>? selected,
    Set<int>? reviewing,
    RxReviewNotice? notice,
  }) => RxHistoryState(
    status: status ?? this.status,
    filter: filter ?? this.filter,
    message: message,
    entries: entries ?? this.entries,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
    selected: selected ?? this.selected,
    reviewing: reviewing ?? this.reviewing,
    notice: notice,
  );

  @override
  List<Object?> get props => [
    status,
    filter,
    message,
    entries,
    page,
    hasNext,
    nextPageFailed,
    selected,
    reviewing,
    notice,
  ];
}

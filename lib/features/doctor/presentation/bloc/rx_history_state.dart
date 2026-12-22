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

  @override
  List<Object?> get props => [doctorId, doctor, from, to];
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

  const RxHistoryState({
    this.status = RxHistoryStatus.loading,
    this.filter = const RxHistoryFilter(),
    this.message,
    this.entries = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
  });

  /// [message] is cleared when it is left out.
  RxHistoryState copyWith({
    RxHistoryStatus? status,
    String? message,
    List<RxEntity>? entries,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
  }) => RxHistoryState(
    status: status ?? this.status,
    filter: filter,
    message: message,
    entries: entries ?? this.entries,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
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
  ];
}

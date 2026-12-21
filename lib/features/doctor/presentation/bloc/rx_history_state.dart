part of 'rx_history_bloc.dart';

enum RxHistoryStatus { loading, loaded, failed }

class RxHistoryState extends Equatable {
  final RxHistoryStatus status;

  /// Why the entries couldn't be loaded.
  final String? message;

  /// Kept while they are refreshed.
  final List<RxEntity> entries;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  const RxHistoryState({
    this.status = RxHistoryStatus.loading,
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
    message: message,
    entries: entries ?? this.entries,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    nextPageFailed: nextPageFailed ?? this.nextPageFailed,
  );

  @override
  List<Object?> get props => [
    status,
    message,
    entries,
    page,
    hasNext,
    nextPageFailed,
  ];
}

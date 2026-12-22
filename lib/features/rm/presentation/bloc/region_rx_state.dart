part of 'region_rx_bloc.dart';

enum RegionRxStatus { loading, loaded, failed }

class RegionRxState extends Equatable {
  final RegionRxStatus status;

  final RegionRxFilter filter;

  /// Why the entries couldn't be loaded.
  final String? message;

  /// Kept while they are refreshed.
  final List<RxEntity> entries;
  final int page;
  final bool hasNext;
  final bool nextPageFailed;

  /// The entries that match the filter, on all pages.
  final int totalCount;

  const RegionRxState({
    this.status = RegionRxStatus.loading,
    this.filter = const RegionRxFilter(),
    this.message,
    this.entries = const [],
    this.page = 1,
    this.hasNext = false,
    this.nextPageFailed = false,
    this.totalCount = 0,
  });

  /// [message] is cleared when it is left out.
  RegionRxState copyWith({
    RegionRxStatus? status,
    String? message,
    List<RxEntity>? entries,
    int? page,
    bool? hasNext,
    bool? nextPageFailed,
    int? totalCount,
  }) => RegionRxState(
    status: status ?? this.status,
    filter: filter,
    message: message,
    entries: entries ?? this.entries,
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
    entries,
    page,
    hasNext,
    nextPageFailed,
    totalCount,
  ];
}

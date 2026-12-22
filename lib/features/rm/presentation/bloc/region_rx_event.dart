part of 'region_rx_bloc.dart';

sealed class RegionRxEvent extends Equatable {
  const RegionRxEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again.
class RegionRxRequested extends RegionRxEvent {
  const RegionRxRequested({this.filter});

  /// Null keeps the current filter.
  final RegionRxFilter? filter;

  @override
  List<Object?> get props => [filter];
}

class RegionRxNextPageRequested extends RegionRxEvent {
  const RegionRxNextPageRequested();
}

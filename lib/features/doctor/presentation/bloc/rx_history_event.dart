part of 'rx_history_bloc.dart';

sealed class RxHistoryEvent extends Equatable {
  const RxHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again.
class RxHistoryRequested extends RxHistoryEvent {
  const RxHistoryRequested({this.filter});

  /// Null keeps the current filter.
  final RxHistoryFilter? filter;

  @override
  List<Object?> get props => [filter];
}

class RxHistoryNextPageRequested extends RxHistoryEvent {
  const RxHistoryNextPageRequested();
}

/// Selects a pending entry, or unselects it.
class RxHistorySelectionToggled extends RxHistoryEvent {
  const RxHistorySelectionToggled(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Selects every pending entry that is loaded, or none when they all are.
class RxHistoryAllSelectionToggled extends RxHistoryEvent {
  const RxHistoryAllSelectionToggled();
}

class RxHistorySelectionCleared extends RxHistoryEvent {
  const RxHistorySelectionCleared();
}

/// Approves or disapproves the entries: all of them, or none.
class RxHistoryReviewed extends RxHistoryEvent {
  const RxHistoryReviewed(this.ids, this.status);

  final List<int> ids;
  final RxStatus status;

  @override
  List<Object?> get props => [ids, status];
}

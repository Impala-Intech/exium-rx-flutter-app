part of 'rx_history_bloc.dart';

sealed class RxHistoryEvent extends Equatable {
  const RxHistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Loads the first page again.
class RxHistoryRequested extends RxHistoryEvent {
  const RxHistoryRequested();
}

class RxHistoryNextPageRequested extends RxHistoryEvent {
  const RxHistoryNextPageRequested();
}

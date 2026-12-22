part of 'colleagues_bloc.dart';

sealed class ColleaguesEvent extends Equatable {
  const ColleaguesEvent();

  @override
  List<Object?> get props => [];
}

class ColleaguesRequested extends ColleaguesEvent {
  const ColleaguesRequested();
}

/// Shows only the colleagues that match [search]; all when it is empty.
class ColleaguesSearched extends ColleaguesEvent {
  const ColleaguesSearched(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

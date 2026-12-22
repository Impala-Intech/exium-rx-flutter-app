part of 'theme_bloc.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

/// Switches between light and dark.
class ThemeToggled extends ThemeEvent {
  const ThemeToggled();
}

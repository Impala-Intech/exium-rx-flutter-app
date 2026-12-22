import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_event.dart';

/// App-wide light/dark toggle. Defaults to light and persists the user's
/// choice so it survives app restarts.
class ThemeBloc extends Bloc<ThemeEvent, ThemeMode> {
  ThemeBloc({required SharedPreferences prefs})
    : _prefs = prefs,
      super(_restore(prefs)) {
    on<ThemeToggled>(_onToggled);
  }

  static const _persistKey = 'theme_mode';

  final SharedPreferences _prefs;

  static ThemeMode _restore(SharedPreferences prefs) {
    return prefs.getBool(_persistKey) == true
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void _onToggled(ThemeToggled event, Emitter<ThemeMode> emit) {
    final mode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(mode);
    _prefs.setBool(_persistKey, mode == ThemeMode.dark);
  }
}

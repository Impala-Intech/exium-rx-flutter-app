import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide light/dark toggle. Defaults to light and persists the user's
/// choice so it survives app restarts.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required SharedPreferences prefs})
    : _prefs = prefs,
      super(_restore(prefs));

  static const _persistKey = 'theme_mode';

  final SharedPreferences _prefs;

  static ThemeMode _restore(SharedPreferences prefs) {
    return prefs.getBool(_persistKey) == true
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void toggle() => _set(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  void _set(ThemeMode mode) {
    emit(mode);
    _prefs.setBool(_persistKey, mode == ThemeMode.dark);
  }
}

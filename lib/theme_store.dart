import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ThemeStore {
  Future<ThemeMode> load();
  Future<void> save(ThemeMode mode);
}

/// Guarda o tema escolhido no próprio aparelho.
class PrefsThemeStore implements ThemeStore {
  static const _key = 'theme_pref';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<ThemeMode> load() async {
    final saved = await _prefs.getString(_key);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  @override
  Future<void> save(ThemeMode mode) => _prefs.setString(_key, mode.name);
}

import 'models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PuzzleRepository {
  static const String _puzzlesKey = 'saved_puzzles_v1';
  static const String _themeKey = 'theme_preference_v1';
  static const String _showConflictsKey = 'show_conflicts_v1';
  static const String _showMatchesKey = 'show_matches_v1';

  Future<List<SudokuPuzzle>> loadPuzzles() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_puzzlesKey);
    if (raw == null || raw.isEmpty) return <SudokuPuzzle>[];
    try {
      return SudokuPuzzle.decodeList(raw)
        ..sort((SudokuPuzzle a, SudokuPuzzle b) =>
            b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      return <SudokuPuzzle>[];
    }
  }

  Future<void> savePuzzles(List<SudokuPuzzle> puzzles) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_puzzlesKey, SudokuPuzzle.encodeList(puzzles));
  }

  Future<void> saveTheme(ThemePreference theme) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, theme.name);
  }

  Future<ThemePreference> loadTheme() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw =
        prefs.getString(_themeKey) ?? ThemePreference.system.name;
    return ThemePreference.values.firstWhere(
      (ThemePreference value) => value.name == raw,
      orElse: () => ThemePreference.system,
    );
  }

  Future<void> saveBool(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<bool> loadBool(String key, {required bool fallback}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? fallback;
  }

  static String get showConflictsKey => _showConflictsKey;
  static String get showMatchesKey => _showMatchesKey;
}

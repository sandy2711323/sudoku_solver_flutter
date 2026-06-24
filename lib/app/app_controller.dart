import 'dart:math';

import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/persistence.dart';
import '../core/sudoku_logic.dart';

class AppController extends ChangeNotifier {
  AppController(this._repository)
      : _validator = SudokuValidator(),
        _solver = SudokuSolver(SudokuValidator());

  final PuzzleRepository _repository;
  final SudokuValidator _validator;
  final SudokuSolver _solver;

  bool isBootstrapped = false;
  ThemePreference themePreference = ThemePreference.system;
  bool showConflicts = true;
  bool showMatches = true;

  List<int> original = List<int>.filled(81, 0);
  List<int> board = List<int>.filled(81, 0);
  int? selectedIndex;
  List<SudokuPuzzle> savedPuzzles = <SudokuPuzzle>[];
  SolveResult? lastSolveResult;
  int explanationStep = 0;

  ValidationResult get validation => _validator.validate(board);
  bool get hasUnsavedContent => board.any((int value) => value != 0);
  bool get isSolved => validation.isComplete && validation.isValid;
  ThemeMode get materialThemeMode {
    switch (themePreference) {
      case ThemePreference.light:
        return ThemeMode.light;
      case ThemePreference.dark:
        return ThemeMode.dark;
      case ThemePreference.system:
        return ThemeMode.system;
    }
  }

  Future<void> bootstrap() async {
    themePreference = await _repository.loadTheme();
    showConflicts = await _repository.loadBool(
      PuzzleRepository.showConflictsKey,
      fallback: true,
    );
    showMatches = await _repository.loadBool(
      PuzzleRepository.showMatchesKey,
      fallback: true,
    );
    savedPuzzles = await _repository.loadPuzzles();
    isBootstrapped = true;
    notifyListeners();
  }

  void newPuzzle() {
    original = List<int>.filled(81, 0);
    board = List<int>.filled(81, 0);
    selectedIndex = 0;
    lastSolveResult = null;
    explanationStep = 0;
    notifyListeners();
  }

  void openPuzzle(SudokuPuzzle puzzle) {
    original = List<int>.from(puzzle.original);
    board = List<int>.from(puzzle.current);
    selectedIndex = 0;
    lastSolveResult = null;
    explanationStep = 0;
    notifyListeners();
  }

  void selectCell(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void moveSelection(int rowDelta, int colDelta) {
    final int current = selectedIndex ?? 0;
    final int row = (current ~/ 9 + rowDelta).clamp(0, 8).toInt();
    final int col = (current % 9 + colDelta).clamp(0, 8).toInt();
    selectedIndex = row * 9 + col;
    notifyListeners();
  }

  void enterValue(int value) {
    final int? index = selectedIndex;
    if (index == null || original[index] != 0) return;
    board[index] = value;
    lastSolveResult = null;
    notifyListeners();
  }

  void clearSelected() => enterValue(0);

  void clearBoard() {
    original = List<int>.filled(81, 0);
    board = List<int>.filled(81, 0);
    selectedIndex = 0;
    lastSolveResult = null;
    explanationStep = 0;
    notifyListeners();
  }

  void resetPuzzle() {
    board = List<int>.from(original);
    lastSolveResult = null;
    explanationStep = 0;
    notifyListeners();
  }

  bool loadPastedPuzzle(String raw) {
    final String numbers =
        raw.replaceAll(RegExp(r'[^0-9.]'), '').replaceAll('.', '0');
    if (numbers.length != 81) return false;
    final List<int> parsed = numbers.split('').map(int.parse).toList();
    original = List<int>.from(parsed);
    board = List<int>.from(parsed);
    selectedIndex = 0;
    lastSolveResult = null;
    explanationStep = 0;
    notifyListeners();
    return true;
  }

  SolveResult solve() {
    final SolveResult result = _solver.solve(board);
    lastSolveResult = result;
    explanationStep = 0;
    // A partially entered board can be valid yet have multiple completions.
    // Show one verified completion instead of treating that as a solver failure.
    if (result.solution != null) {
      board = List<int>.from(result.solution!);
    }
    notifyListeners();
    return result;
  }

  void setExplanationStep(int value) {
    explanationStep =
        value.clamp(0, max(0, (lastSolveResult?.steps.length ?? 1) - 1));
    notifyListeners();
  }

  Future<void> saveCurrentPuzzle({String? name}) async {
    final DateTime now = DateTime.now();
    final String id = '${now.microsecondsSinceEpoch}_${Random().nextInt(9999)}';
    final SudokuPuzzle puzzle = SudokuPuzzle(
      id: id,
      name: name?.trim().isNotEmpty == true
          ? name!.trim()
          : 'Puzzle ${savedPuzzles.length + 1}',
      original: List<int>.from(original),
      current: List<int>.from(board),
      createdAt: now,
      updatedAt: now,
      isSolved: isSolved,
    );
    savedPuzzles = <SudokuPuzzle>[puzzle, ...savedPuzzles];
    await _repository.savePuzzles(savedPuzzles);
    notifyListeners();
  }

  Future<void> deletePuzzle(String id) async {
    savedPuzzles =
        savedPuzzles.where((SudokuPuzzle item) => item.id != id).toList();
    await _repository.savePuzzles(savedPuzzles);
    notifyListeners();
  }

  Future<void> setTheme(ThemePreference value) async {
    themePreference = value;
    await _repository.saveTheme(value);
    notifyListeners();
  }

  Future<void> setShowConflicts(bool value) async {
    showConflicts = value;
    await _repository.saveBool(PuzzleRepository.showConflictsKey, value);
    notifyListeners();
  }

  Future<void> setShowMatches(bool value) async {
    showMatches = value;
    await _repository.saveBool(PuzzleRepository.showMatchesKey, value);
    notifyListeners();
  }
}

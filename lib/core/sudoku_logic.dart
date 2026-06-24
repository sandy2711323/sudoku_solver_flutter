import 'models.dart';

class SudokuValidator {
  static const int size = 9;

  ValidationResult validate(List<int> board) {
    if (board.length != 81) {
      return const ValidationResult(
        conflicts: <int>{},
        isComplete: false,
        message: 'A Sudoku board must contain exactly 81 cells.',
      );
    }
    final Set<int> conflicts = <int>{};
    for (int i = 0; i < board.length; i++) {
      if (board[i] < 0 || board[i] > 9) {
        conflicts.add(i);
      }
    }

    void inspect(List<int> indexes, String groupName) {
      final Map<int, List<int>> positions = <int, List<int>>{};
      for (final int index in indexes) {
        final int value = board[index];
        if (value == 0) continue;
        positions.putIfAbsent(value, () => <int>[]).add(index);
      }
      for (final List<int> duplicates in positions.values) {
        if (duplicates.length > 1) conflicts.addAll(duplicates);
      }
    }

    for (int row = 0; row < size; row++) {
      inspect(List<int>.generate(size, (int col) => row * size + col), 'row');
    }
    for (int col = 0; col < size; col++) {
      inspect(
          List<int>.generate(size, (int row) => row * size + col), 'column');
    }
    for (int boxRow = 0; boxRow < 3; boxRow++) {
      for (int boxCol = 0; boxCol < 3; boxCol++) {
        final List<int> indexes = <int>[];
        for (int row = boxRow * 3; row < boxRow * 3 + 3; row++) {
          for (int col = boxCol * 3; col < boxCol * 3 + 3; col++) {
            indexes.add(row * size + col);
          }
        }
        inspect(indexes, 'box');
      }
    }

    final bool complete = !board.contains(0);
    String? message;
    if (conflicts.isNotEmpty) {
      message = 'Fix highlighted duplicate numbers before solving.';
    } else if (!complete) {
      message = 'Puzzle is valid so far. Fill more cells or solve now.';
    }
    return ValidationResult(
      conflicts: conflicts,
      isComplete: complete,
      message: message,
    );
  }

  Set<int> candidates(List<int> board, int index) {
    if (board[index] != 0) return <int>{};
    final int row = index ~/ 9;
    final int col = index % 9;
    final Set<int> used = <int>{};
    for (int i = 0; i < 9; i++) {
      used.add(board[row * 9 + i]);
      used.add(board[i * 9 + col]);
    }
    final int startRow = (row ~/ 3) * 3;
    final int startCol = (col ~/ 3) * 3;
    for (int r = startRow; r < startRow + 3; r++) {
      for (int c = startCol; c < startCol + 3; c++) {
        used.add(board[r * 9 + c]);
      }
    }
    return <int>{1, 2, 3, 4, 5, 6, 7, 8, 9}.difference(used);
  }

  bool isCompleteAndValid(List<int> board) {
    final ValidationResult result = validate(board);
    return result.isComplete && result.isValid;
  }
}

class SudokuSolver {
  SudokuSolver(this._validator);

  final SudokuValidator _validator;

  SolveResult solve(List<int> input) {
    final ValidationResult validation = _validator.validate(input);
    if (!validation.isValid) {
      return const SolveResult(
        solution: null,
        steps: <SolutionStep>[],
        usedSearch: false,
        solutionCount: 0,
      );
    }

    final List<int> working = List<int>.from(input);
    final List<SolutionStep> steps = <SolutionStep>[];
    bool usedSearch = false;

    // Human-readable naked-single pass before search fallback.
    bool progress = true;
    while (progress) {
      progress = false;
      for (int index = 0; index < 81; index++) {
        if (working[index] != 0) continue;
        final Set<int> options = _validator.candidates(working, index);
        if (options.length == 1) {
          final int value = options.single;
          working[index] = value;
          steps.add(SolutionStep(
            title: 'Naked Single',
            description:
                'R${index ~/ 9 + 1}C${index % 9 + 1} can only be $value.',
            board: List<int>.from(working),
            highlightedIndex: index,
          ));
          progress = true;
        }
      }
    }

    final List<List<int>> solutions = <List<int>>[];
    if (_validator.isCompleteAndValid(working)) {
      solutions.add(List<int>.from(working));
    } else {
      usedSearch = true;
      _search(working, solutions, limit: 2);
    }

    if (solutions.isEmpty) {
      return SolveResult(
        solution: null,
        steps: steps,
        usedSearch: usedSearch,
        solutionCount: 0,
      );
    }

    final List<int> solution = solutions.first;
    if (usedSearch) {
      steps.add(SolutionStep(
        title: 'Search Completion',
        description:
            'Logical single-cell moves were exhausted. The remaining cells were completed with a verified search step.',
        board: List<int>.from(solution),
        isSearchStep: true,
      ));
    }
    return SolveResult(
      solution: solution,
      steps: steps,
      usedSearch: usedSearch,
      solutionCount: solutions.length,
    );
  }

  void _search(List<int> board, List<List<int>> solutions,
      {required int limit}) {
    if (solutions.length >= limit) return;
    int bestIndex = -1;
    Set<int>? bestOptions;
    for (int index = 0; index < 81; index++) {
      if (board[index] != 0) continue;
      final Set<int> options = _validator.candidates(board, index);
      if (options.isEmpty) return;
      if (bestOptions == null || options.length < bestOptions.length) {
        bestIndex = index;
        bestOptions = options;
        if (options.length == 1) break;
      }
    }
    if (bestIndex == -1) {
      if (_validator.isCompleteAndValid(board)) {
        solutions.add(List<int>.from(board));
      }
      return;
    }
    for (final int option in bestOptions!) {
      board[bestIndex] = option;
      _search(board, solutions, limit: limit);
      board[bestIndex] = 0;
      if (solutions.length >= limit) return;
    }
  }
}

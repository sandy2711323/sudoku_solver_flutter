import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_solver/core/sudoku_logic.dart';

void main() {
  final SudokuValidator validator = SudokuValidator();
  final SudokuSolver solver = SudokuSolver(validator);

  const List<int> validPuzzle = <int>[
    5,
    3,
    0,
    0,
    7,
    0,
    0,
    0,
    0,
    6,
    0,
    0,
    1,
    9,
    5,
    0,
    0,
    0,
    0,
    9,
    8,
    0,
    0,
    0,
    0,
    6,
    0,
    8,
    0,
    0,
    0,
    6,
    0,
    0,
    0,
    3,
    4,
    0,
    0,
    8,
    0,
    3,
    0,
    0,
    1,
    7,
    0,
    0,
    0,
    2,
    0,
    0,
    0,
    6,
    0,
    6,
    0,
    0,
    0,
    0,
    2,
    8,
    0,
    0,
    0,
    0,
    4,
    1,
    9,
    0,
    0,
    5,
    0,
    0,
    0,
    0,
    8,
    0,
    0,
    7,
    9,
  ];

  test('validator detects row conflicts', () {
    final List<int> board = List<int>.from(validPuzzle);
    board[2] = 5;
    final result = validator.validate(board);
    expect(result.isValid, isFalse);
    expect(result.conflicts, containsAll(<int>[0, 2]));
  });

  test('solver returns a unique valid solution', () {
    final result = solver.solve(validPuzzle);
    expect(result.solution, isNotNull);
    expect(result.hasUniqueSolution, isTrue);
    expect(validator.isCompleteAndValid(result.solution!), isTrue);
  });
}

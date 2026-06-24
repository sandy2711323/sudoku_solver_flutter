import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sudoku_solver/app/app.dart';

void main() {
  testWidgets('Sudoku Solver boot screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SudokuApp()));
    expect(find.byType(SudokuApp), findsOneWidget);
  });
}

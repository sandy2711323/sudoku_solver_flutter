import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app/app.dart';
import '../app/app_controller.dart';
import '../core/models.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 850), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Semantics(
          label: 'Sudoku Solver loading',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.grid_4x4_rounded,
                    size: 62, color: Colors.white),
              ),
              const SizedBox(height: 22),
              Text('Sudoku Solver',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 14),
              const SizedBox(width: 150, child: LinearProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.watch(appControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku Solver'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _push(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 760;
          final Widget primary = _HomePrimaryActions(controller: controller);
          final Widget recents = _RecentPuzzles(controller: controller);
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: wide
                      ? SingleChildScrollView(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: primary),
                              const SizedBox(width: 28),
                              Expanded(child: recents),
                            ],
                          ),
                        )
                      : ListView(
                          children: <Widget>[
                            primary,
                            const SizedBox(height: 24),
                            recents,
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HomePrimaryActions extends StatelessWidget {
  const _HomePrimaryActions({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.grid_4x4_rounded, size: 48),
              const SizedBox(height: 16),
              Text('Solve any Sudoku.',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text(
                'Enter, validate, solve, learn, and save puzzles offline.',
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  controller.newPuzzle();
                  _push(context, const InputModeScreen());
                },
                icon: const Icon(Icons.add),
                label: const Text('New Puzzle'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _HomeAction(
          icon: Icons.bookmark_outline,
          title: 'Saved Puzzles',
          subtitle: '${controller.savedPuzzles.length} stored locally',
          onTap: () => _push(context, const SavedPuzzlesScreen()),
        ),
        _HomeAction(
          icon: Icons.calendar_today_outlined,
          title: 'Daily Challenge',
          subtitle: 'Premium-ready placeholder',
          onTap: () => _push(context, const DailyChallengeScreen()),
        ),
        _HomeAction(
          icon: Icons.bar_chart_outlined,
          title: 'Statistics',
          subtitle: 'View your solving activity',
          onTap: () => _push(context, const StatisticsScreen()),
        ),
        _HomeAction(
          icon: Icons.emoji_events_outlined,
          title: 'Achievements',
          subtitle: 'Future learning milestones',
          onTap: () => _push(context, const AchievementsScreen()),
        ),
      ],
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _RecentPuzzles extends StatelessWidget {
  const _RecentPuzzles({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final List<SudokuPuzzle> items = controller.savedPuzzles.take(4).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Recent puzzles',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('No saved puzzles yet. Start with a new puzzle.'),
              )
            else
              ...items.map((SudokuPuzzle puzzle) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.grid_3x3_outlined),
                    title: Text(puzzle.name),
                    subtitle: Text(
                      puzzle.isSolved ? 'Solved' : 'Unsolved',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      controller.openPuzzle(puzzle);
                      _push(context, const PuzzleEntryScreen());
                    },
                  )),
          ],
        ),
      ),
    );
  }
}

class InputModeScreen extends ConsumerWidget {
  const InputModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.read(appControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('New Puzzle')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Text('Choose input mode',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              _InputOption(
                icon: Icons.grid_3x3,
                title: 'Manual Entry',
                subtitle: 'Enter numbers directly into the grid.',
                primary: true,
                onTap: () => _push(context, const PuzzleEntryScreen()),
              ),
              _InputOption(
                icon: Icons.content_paste_go_outlined,
                title: 'Paste Puzzle',
                subtitle: 'Paste 81 digits; use 0 or . for empty cells.',
                primary: false,
                onTap: () => _showPasteDialog(context, controller),
              ),
              _InputOption(
                icon: Icons.photo_camera_outlined,
                title: 'Load from Image',
                subtitle: 'OCR scanning is planned for v2.0.',
                primary: false,
                onTap: () => _featureComingSoon(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InputOption extends StatelessWidget {
  const _InputOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Card(
      color: primary ? scheme.primaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 34),
        title: Text(title),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(subtitle),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class PuzzleEntryScreen extends ConsumerStatefulWidget {
  const PuzzleEntryScreen({super.key});

  @override
  ConsumerState<PuzzleEntryScreen> createState() => _PuzzleEntryScreenState();
}

class _PuzzleEntryScreenState extends ConsumerState<PuzzleEntryScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = ref.watch(appControllerProvider);
    final bool hasConflicts =
        controller.showConflicts && controller.validation.conflicts.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Puzzle Entry'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Save puzzle',
            onPressed: controller.hasUnsavedContent
                ? () => _showSaveDialog(context, controller)
                : null,
            icon: const Icon(Icons.save_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (String action) {
              if (action == 'clear') {
                _confirmClear(context, controller);
              }
              if (action == 'reset') {
                _confirmReset(context, controller);
              }
            },
            itemBuilder: (_) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                  value: 'reset', child: Text('Reset puzzle')),
              PopupMenuItem<String>(value: 'clear', child: Text('Clear board')),
            ],
          ),
        ],
      ),
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: (FocusNode node, KeyEvent event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          _handleKey(event, controller);
          return KeyEventResult.handled;
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 850;
            final Widget board = _PuzzleBoard(controller: controller);
            final Widget controls = _PuzzleControls(controller: controller);
            return SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: wide
                        ? SingleChildScrollView(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(flex: 6, child: board),
                                const SizedBox(width: 24),
                                Expanded(flex: 4, child: controls),
                              ],
                            ),
                          )
                        : ListView(
                            children: <Widget>[
                              board,
                              const SizedBox(height: 18),
                              controls,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: hasConflicts
          ? SafeArea(
              child: Container(
                color: Theme.of(context).colorScheme.errorContainer,
                padding: const EdgeInsets.all(12),
                child: Text(
                  controller.validation.message ?? 'Fix highlighted conflicts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  void _handleKey(KeyDownEvent event, AppController controller) {
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      controller.moveSelection(-1, 0);
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      controller.moveSelection(1, 0);
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      controller.moveSelection(0, -1);
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      controller.moveSelection(0, 1);
    }
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      controller.clearSelected();
    }
    final String label = key.keyLabel;
    final int? number = int.tryParse(label);
    if (number != null && number >= 1 && number <= 9) {
      controller.enterValue(number);
    }
  }
}

class _PuzzleBoard extends StatelessWidget {
  const _PuzzleBoard({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // A desktop browser can be wide but short. Cap the board rather than
        // letting the 1:1 grid grow beyond the visible viewport.
        final double maxBoardSize = constraints.maxWidth.clamp(280.0, 620.0);
        return Column(
          children: <Widget>[
            Semantics(
              label: 'Editable Sudoku grid',
              child: SizedBox(
                width: maxBoardSize,
                height: maxBoardSize,
                child: SudokuGrid(
                  board: controller.board,
                  original: controller.original,
                  selectedIndex: controller.selectedIndex,
                  conflicts: controller.showConflicts
                      ? controller.validation.conflicts
                      : <int>{},
                  showMatches: controller.showMatches,
                  onSelected: controller.selectCell,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              controller.validation.conflicts.isEmpty
                  ? 'Valid so far • ${controller.board.where((int e) => e != 0).length}/81 cells filled'
                  : 'Conflict detected — fix highlighted cells',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
      },
    );
  }
}

class _PuzzleControls extends StatelessWidget {
  const _PuzzleControls({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Text('Enter a number',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.35,
              children: <Widget>[
                ...List<Widget>.generate(
                  9,
                  (int index) => OutlinedButton(
                    onPressed: () => controller.enterValue(index + 1),
                    child: Text('${index + 1}',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
                OutlinedButton(
                  onPressed: controller.clearSelected,
                  child: const Icon(Icons.backspace_outlined),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmClear(context, controller),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Clear'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmReset(context, controller),
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _solve(context, controller),
                icon: const Icon(Icons.auto_fix_high),
                label: const Text('Solve Puzzle'),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 6),
            const Text(
              'Keyboard: arrows move • 1–9 enter • Backspace clears',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class SudokuGrid extends StatelessWidget {
  const SudokuGrid({
    super.key,
    required this.board,
    required this.original,
    required this.selectedIndex,
    required this.conflicts,
    required this.showMatches,
    required this.onSelected,
    this.highlightedIndex,
  });

  final List<int> board;
  final List<int> original;
  final int? selectedIndex;
  final Set<int> conflicts;
  final bool showMatches;
  final ValueChanged<int> onSelected;
  final int? highlightedIndex;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int selectedValue = selectedIndex != null ? board[selectedIndex!] : 0;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.onSurface, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 81,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 9,
        ),
        itemBuilder: (BuildContext context, int index) {
          final int row = index ~/ 9;
          final int col = index % 9;
          final bool selected = index == selectedIndex;
          final bool sameRow =
              selectedIndex != null && row == selectedIndex! ~/ 9;
          final bool sameColumn =
              selectedIndex != null && col == selectedIndex! % 9;
          final bool sameBox = selectedIndex != null &&
              row ~/ 3 == (selectedIndex! ~/ 9) ~/ 3 &&
              col ~/ 3 == (selectedIndex! % 9) ~/ 3;
          final bool matching = showMatches &&
              selectedValue != 0 &&
              board[index] == selectedValue;
          final bool conflict = conflicts.contains(index);
          final bool highlighted = index == highlightedIndex;
          Color background = scheme.surface;
          if (sameRow || sameColumn || sameBox) {
            background = scheme.primary.withValues(alpha: 0.08);
          }
          if (matching) {
            background = scheme.secondaryContainer;
          }
          if (conflict) {
            background = scheme.errorContainer;
          }
          if (highlighted) {
            background = scheme.tertiaryContainer;
          }
          if (selected) {
            background = scheme.primaryContainer;
          }

          final BorderSide thin =
              BorderSide(color: scheme.outlineVariant, width: 0.5);
          return Semantics(
            button: true,
            label:
                'Row ${row + 1}, column ${col + 1}, value ${board[index] == 0 ? 'empty' : board[index]}, ${original[index] == 0 ? 'editable' : 'given'}${conflict ? ', conflict' : ''}',
            child: InkWell(
              onTap: () => onSelected(index),
              child: Container(
                decoration: BoxDecoration(
                  color: background,
                  border: Border(
                    top: row % 3 == 0
                        ? BorderSide(
                            color: scheme.onSurface, width: row == 0 ? 0 : 1.7)
                        : thin,
                    left: col % 3 == 0
                        ? BorderSide(
                            color: scheme.onSurface, width: col == 0 ? 0 : 1.7)
                        : thin,
                    right: col == 8
                        ? BorderSide(color: scheme.onSurface, width: 0)
                        : BorderSide.none,
                    bottom: row == 8
                        ? BorderSide(color: scheme.onSurface, width: 0)
                        : BorderSide.none,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  board[index] == 0 ? '' : '${board[index]}',
                  style: TextStyle(
                    fontWeight: original[index] != 0
                        ? FontWeight.w800
                        : FontWeight.w500,
                    fontSize: 20,
                    color: conflict
                        ? scheme.onErrorContainer
                        : original[index] != 0
                            ? scheme.onSurface
                            : scheme.primary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SolutionScreen extends ConsumerWidget {
  const SolutionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.watch(appControllerProvider);
    final SolveResult? result = controller.lastSolveResult;
    if (result == null || result.solution == null) {
      return const Scaffold(
          body: Center(child: Text('No solution available.')));
    }
    final int stepCount = result.steps.length;
    final int visibleStep =
        stepCount == 0 ? 0 : controller.explanationStep.clamp(0, stepCount - 1);
    final SolutionStep? step =
        stepCount == 0 ? null : result.steps[visibleStep];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solution & Explanation'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Save puzzle',
            onPressed: () => _showSaveDialog(context, controller),
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool wide = constraints.maxWidth >= 840;
          final Widget board = Column(
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  // The solution screen must also work in short desktop browser
                  // windows. Keep the 9×9 board inside a reliable visual cap.
                  final double boardSize =
                      constraints.maxWidth.clamp(280.0, 540.0).toDouble();
                  return Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: boardSize,
                      height: boardSize,
                      child: SudokuGrid(
                        board: step?.board ?? result.solution!,
                        original: controller.original,
                        selectedIndex: step?.highlightedIndex,
                        conflicts: const <int>{},
                        showMatches: false,
                        highlightedIndex: step?.highlightedIndex,
                        onSelected: (_) {},
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Chip(
                avatar: const Icon(Icons.check_circle_outline),
                label: Text(
                  result.usedSearch
                      ? 'Solved with logical steps and verified search'
                      : 'Solved with logical steps',
                ),
              ),
            ],
          );
          final Widget explanation = Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('Solution summary',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text('Recorded explanation steps: $stepCount'),
                  Text(
                    result.hasUniqueSolution
                        ? 'Unique solution: Yes'
                        : 'Multiple completions detected — this board has more than one valid final arrangement.',
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Note: v1 records Naked Singles. When those are not enough, '
                    'it uses a safe search solver and labels that result clearly.',
                  ),
                  if (step != null) ...<Widget>[
                    const Divider(height: 32),
                    Text('Step ${visibleStep + 1} of $stepCount',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    Text(step.title,
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(step.description),
                    if (step.isSearchStep) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        'This is a search fallback, not a human-style logical deduction.',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: visibleStep > 0
                                ? () => controller
                                    .setExplanationStep(visibleStep - 1)
                                : null,
                            child: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: visibleStep < stepCount - 1
                                ? () => controller
                                    .setExplanationStep(visibleStep + 1)
                                : null,
                            child: const Text('Next'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.resetPuzzle();
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                            builder: (_) => const PuzzleEntryScreen()),
                        (Route<dynamic> route) => route.isFirst,
                      );
                    },
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Return to original puzzle'),
                  ),
                ],
              ),
            ),
          );
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: wide
                      ? SingleChildScrollView(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(flex: 5, child: board),
                              const SizedBox(width: 28),
                              Expanded(flex: 5, child: explanation),
                            ],
                          ),
                        )
                      : ListView(
                          children: <Widget>[
                            board,
                            const SizedBox(height: 18),
                            explanation,
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SavedPuzzlesScreen extends ConsumerWidget {
  const SavedPuzzlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.watch(appControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Puzzles')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: controller.savedPuzzles.isEmpty
          ? const Center(child: Text('No saved puzzles yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: controller.savedPuzzles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final SudokuPuzzle puzzle = controller.savedPuzzles[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.grid_3x3_outlined),
                    title: Text(puzzle.name),
                    subtitle: Text(
                      '${puzzle.isSolved ? 'Solved' : 'Unsolved'} • ${_dateLabel(puzzle.updatedAt)}',
                    ),
                    onTap: () {
                      controller.openPuzzle(puzzle);
                      _push(context, const PuzzleEntryScreen());
                    },
                    trailing: PopupMenuButton<String>(
                      onSelected: (String value) async {
                        if (value == 'open') {
                          controller.openPuzzle(puzzle);
                          _push(context, const PuzzleEntryScreen());
                        }
                        if (value == 'delete') {
                          await controller.deletePuzzle(puzzle.id);
                        }
                      },
                      itemBuilder: (_) => const <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                            value: 'open', child: Text('Open')),
                        PopupMenuItem<String>(
                            value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.watch(appControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: ListTile(
              title: const Text('Theme'),
              trailing: DropdownButton<ThemePreference>(
                value: controller.themePreference,
                underline: const SizedBox.shrink(),
                onChanged: (ThemePreference? value) {
                  if (value != null) {
                    controller.setTheme(value);
                  }
                },
                items: ThemePreference.values
                    .map((ThemePreference theme) =>
                        DropdownMenuItem<ThemePreference>(
                          value: theme,
                          child: Text(theme.name[0].toUpperCase() +
                              theme.name.substring(1)),
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Grid', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: const Text('Highlight conflicts'),
                  value: controller.showConflicts,
                  onChanged: controller.setShowConflicts,
                ),
                SwitchListTile(
                  title: const Text('Highlight matching numbers'),
                  value: controller.showMatches,
                  onChanged: controller.setShowMatches,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Accessibility', style: Theme.of(context).textTheme.titleMedium),
          const Card(
            child: ListTile(
              leading: Icon(Icons.accessibility_new),
              title: Text('Keyboard and screen reader support'),
              subtitle: Text(
                  'Arrow keys, semantic cell labels, visible focus and color-independent errors are enabled.'),
            ),
          ),
          const SizedBox(height: 16),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Sudoku Solver'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _push(context, const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppController controller = ref.watch(appControllerProvider);
    final int solved =
        controller.savedPuzzles.where((SudokuPuzzle p) => p.isSolved).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          children: <Widget>[
            _StatCard(
                label: 'Saved puzzles',
                value: '${controller.savedPuzzles.length}'),
            _StatCard(label: 'Solved', value: '$solved'),
            const _StatCard(label: 'Best time', value: '—'),
            const _StatCard(label: 'Accuracy', value: '—'),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(label),
          ]),
        ),
      );
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Achievements')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const <Widget>[
            _PlaceholderTile('First Solve', 'Solve your first puzzle.',
                Icons.check_circle_outline),
            _PlaceholderTile('Speed Solver',
                'Solve a puzzle under two minutes.', Icons.timer_outlined),
            _PlaceholderTile('Perfect Solve', 'Solve without conflicts.',
                Icons.workspace_premium_outlined),
          ],
        ),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
        body: const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
            SizedBox(height: 12),
            Text('Local Player'),
            SizedBox(height: 8),
            Text('Accounts and sync are planned for a future release.'),
          ]),
        ),
      );
}

class _PlaceholderTile extends StatelessWidget {
  const _PlaceholderTile(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.lock_outline),
        ),
      );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const <Widget>[
            ListTile(
                leading: Icon(Icons.grid_4x4),
                title: Text('Sudoku Solver'),
                subtitle: Text('Version 1.0.0')),
            Divider(),
            ListTile(
                title: Text('Privacy'),
                subtitle: Text(
                    'Puzzles are stored locally. No account is required.')),
            ListTile(
                title: Text('Open source licenses'),
                trailing: Icon(Icons.chevron_right)),
          ],
        ),
      );
}

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daily Challenge')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              const Icon(Icons.calendar_today_outlined, size: 64),
              const SizedBox(height: 18),
              Text('Coming in a future release',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              const Text(
                'Daily puzzles need a curated puzzle source or generator service. The app is intentionally solver-first in v1.0.',
                textAlign: TextAlign.center,
              ),
            ]),
          ),
        ),
      );
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (int index) {
        if (index == currentIndex) {
          return;
        }
        final Widget screen = switch (index) {
          0 => const HomeScreen(),
          1 => const SavedPuzzlesScreen(),
          2 => const StatisticsScreen(),
          _ => const ProfileScreen(),
        };
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => screen),
          (Route<dynamic> route) => false,
        );
      },
      destinations: const <NavigationDestination>[
        NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home'),
        NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved'),
        NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats'),
        NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile'),
      ],
    );
  }
}

void _push(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

Future<void> _showPasteDialog(
    BuildContext context, AppController controller) async {
  final TextEditingController input = TextEditingController();
  final bool? accepted = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Paste Sudoku'),
      content: TextField(
        controller: input,
        minLines: 3,
        maxLines: 5,
        decoration: const InputDecoration(
          hintText: 'Paste 81 digits. Use 0 or . for empty cells.',
        ),
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Load')),
      ],
    ),
  );
  if (accepted == true) {
    final bool loaded = controller.loadPastedPuzzle(input.text);
    if (!context.mounted) {
      return;
    }
    if (loaded) {
      _push(context, const PuzzleEntryScreen());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Please provide exactly 81 digits, 0, or . characters.')),
      );
    }
  }
}

Future<void> _showSaveDialog(
    BuildContext context, AppController controller) async {
  final TextEditingController input = TextEditingController(text: 'My Sudoku');
  final bool? save = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Save Puzzle'),
      content: TextField(
        controller: input,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Puzzle name'),
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save')),
      ],
    ),
  );
  if (save == true) {
    await controller.saveCurrentPuzzle(name: input.text);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Puzzle saved locally.')),
    );
  }
}

Future<void> _confirmClear(
    BuildContext context, AppController controller) async {
  final bool? clear = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Clear Puzzle'),
      content: const Text('This removes all values from the board. Continue?'),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Clear'),
        ),
      ],
    ),
  );
  if (clear == true) {
    controller.clearBoard();
  }
}

Future<void> _confirmReset(
    BuildContext context, AppController controller) async {
  final bool? reset = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: const Text('Reset Puzzle'),
      content: const Text('Reset all changes to the original puzzle?'),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset')),
      ],
    ),
  );
  if (reset == true) {
    controller.resetPuzzle();
  }
}

Future<void> _solve(BuildContext context, AppController controller) async {
  if (!controller.validation.isValid) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fix conflicts before solving.')),
    );
    return;
  }
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Row(children: <Widget>[
        CircularProgressIndicator(),
        SizedBox(width: 18),
        Text('Solving puzzle…'),
      ]),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 220));
  final SolveResult result = controller.solve();
  if (!context.mounted) {
    return;
  }
  Navigator.of(context).pop();
  if (result.solution == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This puzzle has no valid solution.')),
    );
    return;
  }
  if (!result.hasUniqueSolution) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'More than one completion exists. Showing one valid solution; check that every clue was entered.',
        ),
        duration: Duration(seconds: 5),
      ),
    );
  }
  _push(context, const SolutionScreen());
}

void _featureComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Image scanning/OCR is planned for v2.0.')),
  );
}

String _dateLabel(DateTime value) {
  return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
}

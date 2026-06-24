import 'dart:convert';

enum ThemePreference { system, light, dark }

class SudokuPuzzle {
  const SudokuPuzzle({
    required this.id,
    required this.name,
    required this.original,
    required this.current,
    required this.createdAt,
    required this.updatedAt,
    this.isSolved = false,
  });

  final String id;
  final String name;
  final List<int> original;
  final List<int> current;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSolved;

  SudokuPuzzle copyWith({
    String? id,
    String? name,
    List<int>? original,
    List<int>? current,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSolved,
  }) {
    return SudokuPuzzle(
      id: id ?? this.id,
      name: name ?? this.name,
      original: original ?? this.original,
      current: current ?? this.current,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSolved: isSolved ?? this.isSolved,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'original': original,
        'current': current,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSolved': isSolved,
      };

  factory SudokuPuzzle.fromJson(Map<String, dynamic> json) {
    return SudokuPuzzle(
      id: json['id'] as String,
      name: json['name'] as String,
      original: List<int>.from(json['original'] as List<dynamic>),
      current: List<int>.from(json['current'] as List<dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSolved: json['isSolved'] as bool? ?? false,
    );
  }

  static String encodeList(List<SudokuPuzzle> puzzles) =>
      jsonEncode(puzzles.map((SudokuPuzzle p) => p.toJson()).toList());

  static List<SudokuPuzzle> decodeList(String raw) {
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((dynamic item) =>
            SudokuPuzzle.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

class ValidationResult {
  const ValidationResult({
    required this.conflicts,
    required this.isComplete,
    this.message,
  });

  final Set<int> conflicts;
  final bool isComplete;
  final String? message;

  bool get isValid => conflicts.isEmpty;
}

class SolveResult {
  const SolveResult({
    required this.solution,
    required this.steps,
    required this.usedSearch,
    required this.solutionCount,
  });

  final List<int>? solution;
  final List<SolutionStep> steps;
  final bool usedSearch;
  final int solutionCount;

  bool get isSolved => solution != null;
  bool get hasUniqueSolution => solutionCount == 1;
}

class SolutionStep {
  const SolutionStep({
    required this.title,
    required this.description,
    required this.board,
    this.highlightedIndex,
    this.isSearchStep = false,
  });

  final String title;
  final String description;
  final List<int> board;
  final int? highlightedIndex;
  final bool isSearchStep;
}

# Architecture

The source is intentionally split into:

- `lib/core`: immutable data models, validation, solver and persistence abstraction.
- `lib/app`: global app controller, theme and bootstrap.
- `lib/features`: screen-oriented presentation code.

`AppController` is a `ChangeNotifier` exposed by Riverpod. This keeps the core solver independent and directly unit-testable while allowing the app to scale into separate feature providers later.

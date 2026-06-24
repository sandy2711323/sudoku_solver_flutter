# Multiple Solutions: Cause and Fix

## What happened

A Sudoku can be **valid** while still having more than one valid completion.
That occurs when one or more original clues were skipped or placed in a
different row/column.

In the supplied screenshots, the first visible app row contains `3` and `9`
in columns 7 and 8. Those correspond to row 4 of the small reference image,
not row 1. This indicates that the first three rows of the reference puzzle
were not entered into the app, so the board is under-constrained.

## Correct source grid

Use `0` for blank cells:

```text
010040600
020500031
400300000
000000390
600070005
073000000
000004002
860002050
007080010
```

## App behavior changed

The app now:
1. Solves and displays one verified valid completion even if the input allows
   multiple completions.
2. Shows a clear warning asking the user to verify that all original clues
   were entered.
3. Keeps the `Unique solution` status in the explanation screen.

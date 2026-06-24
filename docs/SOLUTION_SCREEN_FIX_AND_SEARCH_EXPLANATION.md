# Solution Screen Fix and Search Explanation

## 1. Bottom overflow fixed

The Solution & Explanation desktop layout previously placed the solved board and
the explanation card in a non-scrollable `Row`. On a browser with limited height,
the 9×9 board could extend below the visible window and Flutter showed the
yellow/black `BOTTOM OVERFLOWED` warning.

The solution screen now:

- wraps the desktop two-column layout in `SingleChildScrollView`;
- caps the solved board at 540 logical pixels;
- keeps the mobile layout as a normal vertical list.

This means users can always scroll to the full grid and actions instead of seeing
an overflow warning.

## 2. What “Search Completion” means

The current app has a deliberately honest two-phase solver:

1. It first applies simple **Naked Single** moves:
   a cell has exactly one legal candidate.
2. If those simple moves no longer advance the board, it uses a verified
   backtracking / constraint search to finish the puzzle.

“Search Completion” means phase 2 was used. It is not a wrong answer and it
does not mean the puzzle is invalid. It means the initial release does not yet
implement enough human-style strategies (such as Hidden Singles, Pairs,
Locked Candidates, X-Wing, etc.) to explain every remaining move individually.

The app labels this clearly so it never claims that a computer search step is a
human-style logical deduction.

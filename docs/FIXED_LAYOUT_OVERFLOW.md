# Fixed Web/Desktop Layout Overflow

Fixed the two overflow conditions shown in the screenshots:

1. Home screen: on wide browser windows, the left action column could exceed
   the available vertical viewport. The two-column home layout now scrolls vertically.

2. Puzzle Entry / Solution: a wide but short browser window could force the
   9×9 grid beyond the bottom of the viewport. The grid is now capped at
   620 logical pixels and the wide layout can scroll vertically.

This preserves the split desktop layout while ensuring phone, tablet, web,
and desktop screens remain usable at shorter heights.

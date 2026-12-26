# Debug log

Every problem found in a full check, newest first. Read this before a check, add to it after.

## 2026-12-26: final check of the board on every job

Fixed:
- The looking glass stayed on screen over the counter after "Start It Yourself" on a book.
- Six kinds of small text were 11–12px (small buttons, "The text — how far will you go?", Plain/Sensational labels, sensation numbers, the reason under print buttons, "On a sheet"). Now about 13px.
- The book's title-page proof was squashed in the left column, the corner and the large view.
- Starting a print while the board was still being drawn caused a hidden error (drawing at no size).
- Woodcut jobs had no "Asked for" line and no tally (accuracy, sensation, extra sales, what the job pays). Both added.

Still open:
- The labels at the top of the side panels are 12.5px.
- On narrow screens (no board), woodcut jobs still have no tally.
- A woodcut job only ever offers the block it asks for, so the stand-in wording in its tally never shows (by design).

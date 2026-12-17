# Woodcut tools

Every figure piece in `assets/cuts/` is cut from a scan in `assets/sources/`
by a recipe stored with it in `data/woodcuts.js`: the outline drawn round it
on the scan, the holes cut out of it, the ink threshold and clean-up settings,
an optional hand-painted layer, and its anchors (where the chin, the face top,
the hand and the feet are, in scan pixels). The game and the editor share one
cutter, `data/cutter.js`, so a piece always looks the same in both.

## Editing a piece: the Block-Cutter's Bench

Open `cut-editor.html` (from the game: *Edit the woodcut pictures*, below the
list of people). Every picture in the game is in the list on the left, by kind
(click a heading to fold it); type in *Find a picture* to search by name,
id or source file. `cut-editor.html#witch` opens one directly.

**Customers' portraits** are in the list too (ids `face-<character>`): drag a
corner of the frame to resize it (it keeps the 4:5 shape) or drag inside it to
move it; *Smooth the grain* takes out speckle, and *Solid ink below* / *Clean
paper above* set the tones (or tick *Stretch the tones by itself*). The oval on
the right is how it shows in the game.

- **Outline** — drag the red points; click a line to add a point; right-click
  (or Alt-click) a point to remove it. *Add a part* draws another outline that
  belongs to the piece; *Add a hole* draws a blue shape cut out of it.
- **Paint** — over the scan, for what the outline can't do:
  *Ink* adds black, *Paper* makes white inside the figure (and rubs out ink),
  *Fill* puts paper behind the scan's lines and keeps them (a pale face that
  comes out see-through), *Cut away* removes, *Unpaint* goes back to the
  automatic cut.
- **Anchors** — drag the chin, the top of the face, the hand and the foot line.
- The sliders: *Ink darker than* (the threshold), *Soften*, *Drop specks under*,
  *Bridge gaps of* (how the paper inside is found), *Drop thin lines*.
  Below them: lift (for fliers), size and rotation (creatures and held things).
- Undo / Redo (Ctrl+Z, Ctrl+Shift+Z). *Show the cut* overlays the result.
  The right-hand side shows the piece alone and in two figures.

**Save in this browser** and the game in the same browser uses your edit at
once (it notes how many pictures you have edited). *Back to the original*
drops your edit of that piece.

## Making edits part of the game

Edits saved in a browser stay in that browser. To put them in the repository:

1. In the editor, *Download them* (or *Copy all my edits* and save the text to
   a file — the download is blocked in some embedded viewers; the clipboard
   works).
2. Run

   ```bash
   node tools/woodcuts/apply-edits.js type-high-cut-edits.json
   ```

   It merges the recipes into `data/woodcuts.js`, saves painted layers as
   `assets/cuts/paint/<id>.png`, and re-cuts those pieces. Portrait edits go
   into `data/portraits.js` and the portraits are re-cropped.

Or send the file over and it will be applied for you.

## Kinds of piece

`base` (a body), `head`, `held`, `feet`, `scene` (a background, its outline
is a rectangle crop, shown beside the figure), `block` (an emblem block, cut
in quarters) and `popup` (a picture for the news pop-ups, also a
crop; the caption → picture table is `PICTURES` in
`data/type-high-content.js`).

## Other scripts

- `node tools/woodcuts/build.js [id ...]` — re-cut pieces from their recipes
  (all of them with no ids). Needs Playwright with Chromium; it serves the
  repository itself and runs the cutter in the editor's build mode.
- `python3 tools/woodcuts/grid.py scan out.png x0 y0 x1 y1 step scale` — a
  scan crop with a labelled grid, for reading coordinates off it.

## Replacing a piece outright

Any PNG can stand in for a piece: black ink, white paper inside, transparent
outside. Creatures at the feet and backgrounds are fitted to size, so a new
file just works (see `assets/cuts/README.md`). A body, head or held thing is
placed by its anchors, so either keep the canvas size or re-anchor it in the
editor.

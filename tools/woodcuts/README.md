# Woodcut tools

Every figure piece in `assets/cuts/` is cut from a scan in `assets/sources/`
by a recipe stored with it in `data/woodcuts.js`: the outline drawn round it
on the scan, the holes cut out of it, the ink threshold and clean-up settings,
an optional hand-painted layer, and its anchors (where the chin, the face top
and the feet are, in scan pixels). The game and the editor share one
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
- **Anchors** — drag the chin, the top of the face and the foot line.
- The sliders: *Ink darker than* (the threshold), *Soften*, *Drop specks under*,
  *Bridge gaps of* (how the paper inside is found), *Drop thin lines*.
  Below them: lift (for fliers) and size (creatures).
- Undo / Redo (Ctrl+Z, Ctrl+Shift+Z). *Show the cut* overlays the result.
  The right-hand side shows the piece alone and in two figures.

**Save** keeps the edit: the game in the same browser uses it at once (it
notes how many pictures you have edited), and in the artifact the edit is also
stored with the artifact (its `cutEdits` data, painted layers and loaded
pictures as its assets), so it can be made part of the game. *Back to the
original* drops your edit of that piece.

**Download picture** saves the piece as a PNG (cut pieces on a see-through
ground, portraits as framed) to work on in any paint program. **Load
picture…** brings it back: at the same size it goes back in place, see-through
parts becoming paper; at another size it is taken as a new scan, and the
outline (or frame) and anchors need setting again. Either way, Save after.

**Where it's used** (under the preview) lists each pop-up that shows the
picture, the figure-box row and the jobs that ask for it, or the jobs an emblem
block suits; a pop-up's picture can be changed there. **Pop-up pictures…**
(top left) lists every pop-up message (in the shop, stories, chance events,
after a sheet sells) with its picture: choose another and it is saved at once
(in this browser and, in the artifact, as its `popupPics/all` data); *Edit
this picture* opens it. The game lays these choices over `PICTURES` in
`data/type-high-content.js`; to make them permanent, copy them into `PICTURES`.

## Making edits part of the game

Collect the saved edits into a file `{"pieces":{"<id>": <piece>, …}}` (from the
artifact's `cutEdits` data: each `piece` field is the piece as JSON; turn any
`/_blob/<id>` source into a `data:` URL) and run

```bash
node tools/woodcuts/apply-edits.js type-high-cut-edits.json
```

It merges the recipes into `data/woodcuts.js`, saves painted layers as
`assets/cuts/paint/<id>.png` and loaded pictures under `assets/cuts/scans/`
(portraits: `assets/portraits/scans/`), and re-cuts those pieces. Portrait
edits go into `data/portraits.js` and the portraits are re-cropped.

## Kinds of piece

`base` (a body), `head`, `held` (a symbol, a small cut set beside the figure), `feet`, `scene` (a background, its outline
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
file just works (see `assets/cuts/README.md`). A body or head is
placed by its anchors, so either keep the canvas size or re-anchor it in the
editor.

## Tracing outlines automatically (outline.py)

`python3 tools/woodcuts/outline.py spec.json` traces each piece's outline from its scan: dark lines inside a
box, closed up, holes filled, the biggest part kept (or the part at `seed`). A `chin` with a `headbox` splits
a figure into body and head. Optional: `erase` boxes, `add` boxes, `cuty` (drop everything below), `invert`
(light lines on a black ground). Previews and `polys.json` go to `$OUT`. The 2026-12-27 batch is
`batch-2026-12-27.json`.

## The artifact's file limit (inline.js)

The game artifact holds at most 512 files and is full. Pieces cut after that are listed in `inline.txt`;
`node tools/woodcuts/inline.js out.js` writes a copy of data/woodcuts.js with their pictures inside it, and that
copy is the one sent to the artifact. The repository keeps ordinary PNGs.
The artifact is also close to its 256 MiB cap; sheets 6 and 7 of assets/sources/sheets were re-saved at JPEG
quality 85 (same size and pixels' places) to make room. Re-save more sheets the same way if a later batch needs it.

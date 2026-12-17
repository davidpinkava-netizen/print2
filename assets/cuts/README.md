# The woodcut pieces

Every figure piece in the game is a PNG here, cut from a scan in
`assets/sources/`. The easiest way to change one is the editor,
`cut-editor.html` (see [`tools/woodcuts/README.md`](../../tools/woodcuts/README.md)):
move its outline, paint ink or paper, move its anchors, and the game uses the
result at once. Editing or replacing the PNGs by hand also works, as below;
but a piece re-cut from its recipe (`node tools/woodcuts/build.js`) is made
fresh from the scan, so for lasting changes prefer the editor.

`paint/` holds hand-painted layers laid over a scan when a piece is cut.

## Creatures at the feet — drop-in

`cat`, `snake`, `toad` (a drawn stand-in), `holt`, `sacke`, `jarmara`,
`vinegartom`, `newes`, `hog`, `blackdog`, `dancedog`, `dogimps`, `beast`,
`crow`, `raven`, `owl`, `batraven`, `impbird`, `impfly`, `impdragon`,
`wingserpent`, `badger`.

Replace the file with any picture of the creature and reload: it is fitted to
the creature's height (`size` in `data/woodcuts.js`, or the editor's size box)
and stood on the ground beside the figure. For the best result:

- crop tight to the animal, its feet at the bottom edge, facing either way;
- pure black and white; a white background is fine (it disappears), and a
  transparent one is better if the creature overlaps the figure;
- any size, but about 150–300 px tall is plenty.

## Bodies, heads, held things — same size, or re-anchor

These are placed by points measured on the picture (where the chin, the hand
and the feet are), stored in `data/woodcuts.js`. You can retouch them freely
as long as the canvas size stays the same: clean up specks, fill gaps, redraw
lines. If you crop or resize one, send it over (or re-run the tools in
`tools/woodcuts/`) so the anchor points are measured again.

The white inside each figure is deliberate: it's the paper of the plug, and
it covers whatever is behind it. Keep it white; keep the outside transparent.

`hanged`, `hangedwoman` and `broomdevil` are whole cuts: head included.

## Backgrounds — drop-in

`bg-gallows`, `bg-town`, `bg-room`, `bg-heath` (drawn stand-ins for now).

A background fills the whole block, 2:3 (400 × 600 px is plenty), behind the
figure. Replace the file and reload. It is drawn with multiply, so a white
ground stays white; the figure's white plug covers the middle, so keep the
interest at the top, the sides and the ground line. If the picture isn't 2:3
it is cropped to fit, from the centre.

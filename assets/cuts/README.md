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

## Bodies and heads — same size, or re-anchor

These are placed by points measured on the picture (where the chin and the
feet are), stored in `data/woodcuts.js`. You can retouch them freely
as long as the canvas size stays the same: clean up specks, fill gaps, redraw
lines. If you crop or resize one, send it over (or re-run the tools in
`tools/woodcuts/`) so the anchor points are measured again.

The white inside each figure is deliberate: it's the paper of the plug, and
it covers whatever is behind it. Keep it white; keep the outside transparent.

`hanged`, `hangedwoman` and `broomdevil` are whole cuts: head included.

## Symbols — drop-in

`book`, `knife`, `poppet` (kind `held`): small cuts set in their own column
beside the figure, fitted to a box, so any picture of any size works.

## Backgrounds

`gallows`, `town`, `room`, `heath` (kind `scene`), cut from pages of *The
History of Witches and Wizards* (1720). `town` keeps only the hills, trees
and cottage along the top of the wagon cut, and the ground along its foot;
the wagon and the men are left out. They fill the whole block, behind the
figure's side: when a job has a background the picture goes wide, with the
background on the left at its own proportions and the figure beside it on the
right, like two cuts set side by side on a ballad sheet. Edit them in the
Block-Cutter's Bench like any piece (the outline is the crop); any shape works.

## Emblem blocks

`lovers`, `arms`, `comet`, `sun` (kind `block`): the stock blocks for jobs
that ask for an emblem rather than a figure. Each is a real woodcut, cut in
four quarters for the carving. Edit or replace them like any piece.

## Pictures for the pop-ups

`pop*.png` (kind `popup`): the illustrations shown at the top of the news
pop-ups. Which picture goes with which caption is the `PICTURES` table in
`data/type-high-content.js`. Edit them in the Bench as well; captions with no
picture show "Illustration to come".

Eleven pieces first cut from a c.1700 witch-pamphlet series (periwigs and long
coats, too late for 1647) were recut from 1600s ballad cuts in the Picture
Library (assets/library/, Roxburghe Ballads; pophanging and gallows from an
original Roxburghe impression): popcrowhouse, pophanging, popriderdoor,
popoldwoman, popriver, popriderled, popdoorway, popcompany, gallows, heath and
town (the maypole street).
The old pop-*.jpg sources stay for the pieces still cut from them (popwagon,
tree, tuft, loppedtree and the spare backgrounds below).

Decorations (kind `decor`), cut from the user's own scans: `tree` (the leafy
tree on the left of pop-oldwoman), `tuft` (the plant at the old woman's feet,
same cut), `loppedtree` (the tree on the right of pop-riderroad) and `bush`
(beside the house in pop-flying).

## Spare backgrounds

Fifteen more backgrounds (kind `scene`) are cut for choosing among in the
editor, not yet in the figure box: printhouse, church, hearth, chamber
(whole pop-up cuts); cottage (pop-crowhouse), houseyard (pop-oldwoman),
tallhouse (pop-flying), cityroofs (pop-devilcity), thames (pop-frost),
cropped to the setting; wood (pop-witchmeet), riverbank (pop-river),
ducking (user2), york (user9), pillory (pop-pillory), street (pop-doorway).
To put one in the game, give it a part in `FIGURE.parts` (slot `scene`).

## Spare pop-up pictures

Eighteen more pop-up pictures (kind `popup`) to choose among under Pop-up
pictures in the editor: popwitchbeast (chained-beast), popdevilgift
(winged-devil), popbroomride (broom-riders), popfeast (devils-feast),
popdance (user1), popducking (user2), popcircle (user7), pophangwitches
(user8), popyork (user9), popfamily (user6), popnewbury (the woodcut on the
newbury title page), popdragons (de-dracone), pophopkins (bm-hopkins),
popblockcutter and poptypesetting (the two Amman woodcuts in assets/),
popworkshop (the Bosse etching, caption cut off), popringdance and popcoach
(details of pop-frost).

## Witch-finder scenes (from witchery.zip)

Cut from the sources in assets/sources/wf-*.jpg:

- Scene blocks (kind `block`, `scene:true` in BLOCKS): wfsabbath, wfimps,
  wffeast, wfstorm, wfdevils, wfbroom, wffire, wfserpent, wfbeasts. They keep
  their own shape, printed wide across the sheet.
- Pop-ups (kind `popup`): popforge, poppitchfork, popwitchflames,
  popfielddevil, popchurchdragon, pophalldragon, popstormship, popseadevil,
  popscholar, popbedside, popthreewomen, popfoxhens, popglobe, poptwopanels,
  popcompact, popfairyring, popflamemaze, popfaustus, popscythe, popwitchfan,
  popgoodfellow, popbier, popraid. The witch-finder story uses several of them.
- The Mowing-Devil (1678 pamphlet): the block mowdevil for Kit Barlow's
  wonder job, the pop-up popflamemaze and the background ringoffire.
  The block was printed without its right-hand border, so all three are cut
  from sources/wf-mowingdevil.jpg, a copy of wf-flamemaze.jpg with that
  border finished as the left-hand one (made with tools/woodcuts/mowingdevil-border.py).
- Spare backgrounds (kind `scene`): drhouse, drstreet, drpool (from the
  Drutenzeitung sheet), fairyring, ringoffire, farmyard.

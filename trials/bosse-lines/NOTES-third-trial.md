# What changed (project: engraver2/godot)
- wood.gdshaderinc: the tone model is new. Ink wanted = from `lo` (full light) to `deep` (deepest shade), plus `side` as a face turns from the candle. One set swells up to `cross_from`; past it a second set, `turn` radians across, does most of the rest. The darker of the two sets is taken; neither bends the other. No third set, no solid black except things of tone 0.
- Light lines are at least 1.15 px and full ink; when too light for all, each second line is left out whole. Heavy ones leave 0.9 px of paper.
- wood.gd: lathes have smooth normals and carry the way along their profile; tubes and slender turned things are lined along their length, squat ones ringed, with the other set at 90 degrees in the shade. Squared iron follows its own axes. Worn edges of timbers are left lighter.
- The candle's place is a global shader value `lamp` (project.godot, set by plate.gd each frame). Round things are also lit from the upper left of the picture (facing()).
- edge.gdshader draws only square creases; contour() is one thin stroke. sheet(): no flecks, no diagonal bands, a third of the weave.
- forme.gdshader: ground cross-hatched dark round bare type, light round inked type. In deep shade the small inked text is still hard to read.
# Numbers to tune
- Per thing in shop.gd (Wood.mat): lo, side, deep, cross_from, turn, open_at (light that counts as full), cracks, wob.
  Plaster 0.29/0.17, wood 0.20/0.28, floor 0.28/0.10, balls -0.08/0.95, paper -0.2/0. turn: plaster 1.57, wood 1.05, floor -1.3 (looks about 60 on screen), cloth 0.5.
- Wood.fine 2.2: least spacing. In cuts(): 0.34/0.09/0.14 waver, 0.30/0.24 weight, 1.15 thinnest line, 0.9 thinnest paper slit, 0.35..0.75 where second lines are left out.
- lit(): ring radii 1.0 and 2.1 px: how fast lines swell at a shadow edge.
# Checks
m.sh and meas.py (motion; meas.py also leaves out an 18 px border), tone.py (local tone), r.sh <scene> <folder>. shaders_before/: the files as they were.

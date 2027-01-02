# The line trial

A copy of the workshop project with Bosse-style lines, to be judged before the game itself is changed. Scene trial.tscn; build the page with web/make.sh. RULEBOOK.md says how Bosse cuts. Folders named below were working folders and are not kept.

# Engraver's notes
Test scene: godot/tests/moire.tscn (driver tests/moire.gd). Run three moves side by side, 24 frames each:

    /tmp/claude-0/s/159579083126/scratchpad/bosse/engraver/run.sh <version> [side push orbit low still]

RES=2560x1440, FRAMES=48, STEP=0.25 may be set before it. Frames: frames/<version>/<move>/000.png ...
By hand: <godot> --path godot --audio-driver Dummy --resolution 1280x720 res://tests/moire.tscn -- <move> <out folder> [frames] [step]
Steps at STEP=1: side 1 cm sideways; push 1.2% of the way in (about 3 cm); orbit 0.75 degrees; low = eye 22 cm off the floor, 1 cm sideways.
The look scales with height, so a 2560x1440 run halved is a supersampled reference of the 1280x720 one.

## Second trial: cut by a hand
The designer chose the finest crossed lines (`Wood.fine` 3.0, `Wood.crossed` true) and found the first trial synthetic. After plate 4 of Bosse's manual (1645): bowed strokes that thin away over a long distance, each with its own waver, weight and lifts, crossing at 27 degrees; outlines heavy in the shade and broken in the light; laid paper. `hand` 0 is ruled, 1 is cut by hand; `laid` is the paper. trial.tscn now shows the whole workshop.

## First trial, for the record: v6: v6 (one swelling set of lines, as in the 1642 workshop prints)
frames/v6/{side,push,orbit,low} (24 each), frames/v6/still/000.png.
Option with lozenges (the shepherd): MANNER=crossed, picture frames/v6x/still/000.png (moves only for the near-identical v5).
Switch in code: Wood.crossed, set before the shop is built. v1 to v5 are earlier crossed versions; v5ref is v5 at 2x size.
Lines keep place, wander and lot at every level: all come from the line's position in cm, never from the level number.

## Numbers to tune
shaders/wood.gdshaderinc: gap 5 (least px between lines at 720 high), SINGLE 0.12 to 0.90 (ink share), SWELL 1.7,
0.322..0.80 in cuts() (where in-between lines come in), CROSS 0.62 rad, FIRST/SECOND/THIRD, run 0.10..0.20 (grazing cut-off), solid_at 0.025.
Per material (scripts/shop.gd): tone, single_at (where bare paper begins), wob; open_at/cross_at/third_at for the crossed manner.
shaders/edge.gdshader: outline 1.6 px, crease 0.9 px. scripts/plate.gd: over 2.0, MOST 1440 (size of the grey picture).

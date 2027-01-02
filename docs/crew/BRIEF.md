# The crew's brief
**The game.** "Type High": a jobbing print shop in London, 1647. This is its workshop mini-game in Godot 4.6: one sheet, from the type case to the drying line and back (Set, Lock up, Wet, Ink, Lay, Pull, Read, Wash, Put back). Played with a mouse in a browser on a desktop. It must be a fun, satisfying MINI-GAME inside a larger game about running the shop: the player will do it many times.

**This round is a review. Change nothing in /home/user/print2.** No commits, nothing published, no messages to anyone outside. Do not start other agents. Work only in your own folder, `S/crew/<your name>/`, where S=/tmp/claude-0/s/159579083126/scratchpad. If you want to try something, make your own copy: `cp -r /home/user/print2/godot S/crew/<your name>/godot` (then run it once with `--headless --path . --import`).

**Read first:** `docs/decisions.md` in /home/user/print2 from the first mention of Godot on (what the designer has already decided), then `godot/README.md` and the scripts that concern you. 

**Settled by the designer; do not argue against it:** two colours only (warm ink on old paper); everything looks like an Abraham Bosse engraving; crossed fine lines, "All" and "Finer" line settings; no thick outlines; no extra decorative marks (tried, looked like dirt); free camera movement must stay possible; period accuracy; the game never lies, and says why when something is refused; nothing under 13 px; no frames or printer's flowers on the game's own windows; plain words, no jargon without explanation; never "%"; modern spelling except on printed sheets.

**Seeing it.** Ready pictures: `S/crew/pictures/play/` (a whole game, in order, by part) and `S/crew/pictures/look/` (one per stage). Look at these before making your own.
This machine has no graphics card: about 1 to 4 frames a second. So you cannot judge speed or smoothness by eye: judge movement from the code (times, curves, springs) and from pictures at chosen moments. The designer has a GTX 1080.
Rendering is scarce. Put `flock $S/crew/render.lock` in front of anything that draws, keep each run under 100 seconds, and stop what you start:
`flock $S/crew/render.lock timeout 100 xvfb-run -a -s "-screen 0 1280x720x24" $S/godot/Godot_v4.6-stable_linux.x86_64 --path <your copy> --audio-driver Dummy --resolution 1280x720 res://tests/look.tscn -- <folder>`
Playing by hand: `GODOT=<that binary> <your copy>/tests/drive.sh <folder> start`, then commands on standard input (read tests/drive.gd for them), then `stop`. Mouse only, as a player would.
Commands are cut off at two minutes.

**Your report:** `S/crew/reports/<your name>.md`, at most 900 words, plain English for a designer who does not code. 
1. Three lines: what works and must not be lost; your verdict.
2. Findings, most important first, at most 12. Each: what is wrong, where (stage, picture or file:line), how you know (seen / measured / read in the code / source), what to do instead, exactly enough to build, and the size of the job (small, middling, large). Mark each **must**, **should** or **could**.
3. What you would take OUT. Every reviewer must name at least one thing.
4. What you are unsure of.
Do not pad. If something is fine, one line. Say plainly what you did not check.
Finish by handing back the report's top five findings in a few lines each.

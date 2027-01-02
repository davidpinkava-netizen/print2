# Type High: the workshop (Godot 4.6)

Open this folder in Godot 4.6 and press Play. One sheet, from the type case to the drying line and back.
The stages follow Joseph Moxon, *Mechanick Exercises* (1683).

- `scripts/main.gd` the nine stages; `shop.gd` the room; `joiner.gd` the press and ink table; `plate.gd`, `wood.gd` + `shaders/` the engraved look (after Abraham Bosse); `copy.gd` the printed page; `hud.gd` the words on screen; `sounds.gd` made-up sounds.
- `tests/play.tscn` plays every stage with a mouse and checks it. `tests/look.tscn` takes a picture of each stage.
- `web/make.sh` builds the browser version into `build/page` (needs the export templates).

`tests/play.tscn` takes a folder and a part (`one`, `two`, `press`, `three` or `all`), so the parts can run side by side. `tests/drive.sh` lets a tester play from outside.

`art/paper.png` is woven from the blank margins of two scans from the Metropolitan Museum of Art; see `trials/bosse-lines/SOURCES.md`, which also holds the sources for the press.

# Type High: the workshop (Godot 4.6)

Open this folder in Godot 4.6 and press Play. Orders come to the counter each morning; choose the words and the page, cut the block, say who prints it, and keep the shop for six weeks.

- `day.tscn`, `scripts/day.gd` the game: the bench and the press. `counter.gd`, which it builds on, is everything said across the counter: orders, promises, hands, purchases, books, stories, Saturdays, the ends. `page.gd` sets out any sheet; `talk.gd` what customers answer.
- `scripts/ledger.gd` every rule of money, stock, talk, name, customers and the law, with no screens in it (prices are the constants at the top); `shelf.gd` keeps the player's place.
- `data/make.js` then `data/pictures.py` take the orders, stories and pictures from the web game (`data/orders.json`, `data/stories.json`, `art/pops`, `art/blocks`, `art/faces`, `art/borders`).
- `scripts/pieces.gd` the forme in real pieces: a sort for every letter, spaces, quads, leads, rules, border, squared blocks and furniture; the pieces of a picture lift, hang and drop. `scripts/glass.gd` the looking glass, drawn only while it is out. Shaders `sort`, `letter`, `carved`, `lens`. `design forme` and `design late` take their pictures.
- `../tools/sounds.py` makes the small sounds of handling.
- `scripts/composer.gd` the screen where a picture is put together, laid out as in the web game: boxes to click on the forme, the pieces on the left, the account on the right. `brandt.gd`, under it, holds his stock, his bag and your box.
- `tests/day.tscn -- <folder> <first|odds|pages|luck|blocks|lesson|trade|law|tales 0-1|soak 0-3|design play|design 0-3|design table|fit 0-3|lines>` plays a day, checks the odds, checks that every page fits, shows the bad prints, shows the cut blocks, plays every order looking for anything over the buttons; `trade` and `law` go through the counter, the paper merchant, the fire, Saturday, the warrant, the endings and saving. Run them side by side only with a different `XDG_DATA_HOME` each, since they share the kept game.
- `--script tests/box.gd` checks the designed pictures against the web game's own answers.
- `--script tests/trade.gd` keeps 300 shops by the rules alone, five sorts of printer, to check that the prices are fair. Run it after changing any price.

The older, hand-played printing (`main.tscn`) is retired but still runs. Its stages follow Joseph Moxon, *Mechanick Exercises* (1683).

- `scripts/main.gd` the nine stages; `shop.gd` the room; `joiner.gd` the press and ink table; `plate.gd`, `wood.gd` + `shaders/` the engraved look (after Abraham Bosse); `copy.gd` the printed page; `hud.gd` the words on screen; `sounds.gd` made-up sounds.
- `tests/play.tscn` plays every stage with a mouse and checks it. `tests/look.tscn` takes a picture of each stage.
- `web/make.sh` builds the browser version into `build/page` (needs the export templates).

`tests/play.tscn` takes a folder and a part (`one`, `two`, `press`, `three` or `all`), so the parts can run side by side. `tests/drive.sh` lets a tester play from outside.

`art/paper.png` is woven from the blank margins of two scans from the Metropolitan Museum of Art; see `trials/bosse-lines/SOURCES.md`, which also holds the sources for the press.

## The dream
`scripts/dream.gd` is the Devil's night: the lane, the houses, the chase. PACE holds how fast you and he go for each kind of words. Its creatures are cut from the block by `python3 data/dream_cuts.py`. Tests: `tests/day.tscn -- <folder> dream <plain|sensational|inflammatory>` takes pictures, `chase` checks that minding the road gets you home and not minding it doesn't. Add `#dream` to the page's address to go straight to it.

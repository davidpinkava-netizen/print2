# Card editor and smaller cards: work in progress (stopped 2026-12-30, the designer went to bed)

**Asked for:** (1) in the look panel, sheets, type, boxwood, words and bars can't be seen while their colours are changed; (2) the cards look stale beside the room: a card editing suite, day and night; (3) all cards and menus are too big and hide the workshop.

**Found:** the panel opens on a shop with nothing hung and no forme on the stone. The night's card colours were never used: `hud.dress` always took the day's.

**Written, NOT yet run or tested:** `looks.gd` (CARD_COLOURS, CARD_DIALS, CARD_STYLES plain/worn/redletter/candlelit, `apply_cards`), `card.gdshader`, `bar.gdshader`, `over.gdshader`, `face.gdshader`, `u_*` globals in project.godot, `hud.gd` (six colour roles, `tint`, shadow settings, group "filmed"), small changes in counter, composer, day, dream; `card` and `card_ink` left out of `data/look.json`'s copy so that the cards' styles serve.

**Still to do**
- `VIEWS.sheets` in day.gd (the line it was to be added to was not matched); check `day.gd` calls `Looks.apply_cards`.
- `suite.gd`: "The shop | The cards" at the top; the cards' own pages (Colours, Paper, Edges, Shadow, Print) and starting styles; `start`, `swap`, `compare` only touch the keys of the half shown; a layer over the cards (CanvasLayer 2, one rectangle for each visible "filmed" panel, `over.gdshader`, `Looks.over`), hidden while a proof is held up; panel can move to the other side.
- Samples: seven sheets on the line and a sample forme with its card (`n-seaman`) on the stone, put away on closing, with clicks kept from the game meanwhile, so that nothing can be printed or bought. Choosing a colour goes to where it is seen.
- Size: `c_size` for all of the hud (canvas scale, about 0.78 to begin with, the same day and night); allow for it at composer.gd `unproject_position` and in day.gd's marks. Order cards rest small at the foot of the room and open under the mouse.
- Tests at full size as they are, one at the small size; the look test counts 61 settings and must change; then pictures, builds, artifact.

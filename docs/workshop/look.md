# The look, second round (begun 2026-12-29)

- Designer: "it all looks just a bit too sparse and hollow"; keep the general feel of engraving, but give it more life. The designer has ideas of their own: hear them before building.
- Asked: how near could it come to a frame of the film "Cromwell" (1970)? What the two frames shown have: most of the picture near black, one warm light from the side, few strong colours (red, orange, gold, white lace), every stuff catching the light in its own way, film grain.
- What seems to make the shop hollow now: large parts are bare paper; one weight of line nearly everywhere; hardly any full black; no tone beneath the lines; wood, plaster, iron and cloth are cut nearly alike.
- Proposed, not decided: deeper blacks and a tone under the lines, as in mezzotint (invented 1642); one strong light and a darker room; a different cut for each material; perhaps one or two flat colours as in a chiaroscuro woodcut. The last would change the rule of two colours: the designer's to decide.

## Trials, 2026-12-29
- **Film still:** the shop taken out of the game (`tests/day.gd`, mode `design dump`) and lit in Blender (`godot/tools/film.py`, `grade.py`). A still picture made slowly, not the running game.
- **The designer's idea, a picture of the shop in few colours:** blue-grey ground, rose where the light begins, pale yellow where it falls full, near-black blue ink with red flecks. Tried in the game's own shaders as "four plates": the global shader value `plates` (0 is the look as it was, 1 the new one); pictures with `design plates`. Not yet decided, not yet in the shared game. Still to do if chosen: the forme, block, letters, cards, bars and dreams in the same colours; night and rain; whether this replaces the rule of two colours.

## Decided 2026-12-29: the designer's colours ("My version")
Dark blue, blue-grey, rose and pale yellow for the workshop. Asked for: suggestions to make it livelier and more atmospheric. Offered, not yet chosen:
1. Candles that breathe: the rose and yellow edge moves with the flame. 2. The day's course: patch of sun crosses the room; cold morning, gold afternoon, red dusk, blue night. 3. A darker room with one strong light on the work. 4. Dust and smoke in the beam, as specks of the yellow plate. 5. Life: a cat, a mouse at night, sheets stirring on the lines, passers-by darkening the window. 6. Plates a hair out of register, more so as talk of the shop grows. 7. A fifth colour, red, kept for the Devil, witch-finder and warrants. 8. Weather: rain running down panes, grey days without yellow.

Built the same day: 1 to 4, film grain, and a set of inks for every week (`scripts/inks.gd`). Still open: 5 to 8.

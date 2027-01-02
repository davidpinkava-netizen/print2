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

## The designer's two Photoshop pictures, 2026-12-30 (`designer-blue.jpg`, `designer-red.jpg`)
The five inks are "not bad", but the designer wants something more like one of these. Measured:
- **Blue:** about four flat tones: cold white (#f9fbfb), slate grey (#71879a) between the lines on unlit wood, navy-black lines (#06192f), ultramarine (#09266d) filling only the deepest shade. No warmth. The lit things are bare white, without lines; edges are lost in them. Lines are bitten and broken, white is flecked slantwise like rough paper.
- **Red:** half the picture is nearly black (median brightness 44 of 255, blue has 131). Colour belongs to the thing, not to the light: oak red-brown, plaster lilac-grey with khaki patches, sheets pink or orange or cream, window white. On wood the light lines are drawn into the dark. Flat islands of colour with hard, stepped edges, no blending. A trace of indigo under the press.
- **Both, against ours:** true whites and true blacks; shade is one solid shape; hard steps in place of soft clouds; rough lines; candles hardly light anything, the window does it all; many more sheets on the line.

Both tried as single pictures, in the game's own shader: `plates` 2 is the blue, 3 the red (`trial()` in `wood.gdshaderinc`, pictures with `design looks`). The played game still uses 1. Only the room by day has been looked at: not the type, the block, night, the cards or the dream.

## Weather by day, a tint a week at night (proposed 2026-12-30, mock-ups only)
The designer's idea: the day changes slightly with the weather, the night's one tone changes weekly. Mock-ups: `mock-day.jpg`, `mock-night.jpg`; made with `design tints` in tests/day.gd (settings in `WEATHERS`; the nights only turn `hue`: 126, 152, 200, 290, 350, 52). Fog is too grey and wants a new try. The night's cards already take the room's colour wholly (`c_take` 1, printed in the night's own inks), so a weekly tint carries them along.

## Sheets, sunlight, flames and the lens

- **Sheets are large whatever the size of the cards.** Held up, a sheet fills the window from edge to edge; beside other things it goes from the upper bar to the lower. "Size of the sheets" (the cards' half of the panel, one size day and night) makes them smaller. "sheet" on the panel holds one up to be looked at.
- **Sheets and proofs are cut from the cards' paper** (`cardpaper.gdshaderinc`): the same colour, fibres, stains, spots, edges and film, by the same settings, but without the ruled line.
- **The page "Air"** has the flames, the sun's ray, the dust and the depth of field. Depth of field starts at 0.
- **The ray** (`air.gdshader`) is reckoned from the real window and the real hour, so it moves over the room with the patch of light on the floor. The stone throws its shadow into it.
- **Flicker.** "How fast they flicker" sets a clock of their own for all flames (candles, hearth, embers, and the light they throw). It never jumps when moved.
- **Colours do not flash.** Each sheet keeps its own paper (`lot`); it used to come from where the sheet stood, so it changed at every step of the way to the press. Between light and shade things now go over by degrees (`past()`), and "Fewer colours" has softened steps.

Pictures: `sun-ray.jpg`, `depth-of-field.jpg`, `sheet-day.jpg`, `sheet-night.jpg`.

## Flames: four styles on trial (not yet in the game)

`flame-styles.jpg`; `shaders/fire.gdshader`, `tests/day.gd design flames` (FL=all, or fire). One flat sheet per candle that turns to the eye, three for the hearth, no particles, no added lamps. A woodcut, B engraved with rays, C painted, D painted and then printed in the room's few colours and specks. At night a white flame is lost against the lit wall, so the pictures give night's fire an amber of its own (ab6cdd and 5936b6 before the film turns all colours).

The pewter plate over the hearth is taken down; the tankard stays.

**The designer's choice: a photographed fire cut by a threshold.** `flames-film.mp4`: three tones, one tone, and a candle in the same manner. One picture, `art/flames.png` (48 frames, 8 by 6, 720 kB, laid out by `tools/flames.py`), on one sheet; the shader cuts it to hard shapes (style 5 three tones, 6 one) and plays it at 12½ pictures a second. Black shapes would be lost against the dark fireback, so it is the light that is kept and the dark that is clear.

Film: "Kaminfeuer" by Larvis, Wikimedia Commons, CC BY-SA 4.0 (https://commons.wikimedia.org/wiki/File:Kaminfeuer.webm), cropped, turned grey and cut to a loop. The maker must be named in the game's credits, and `flames.png` stays under the same licence.

Smudged (the designer's thought): `flames-smudged.mp4`, crisp, slight (0.45), strong (1.0), and a candle at 0.45. The picture is softened, drawn out upward, with a trace of the one before still wet. Slight keeps the cut shapes; strong begins to look out of focus.

## The flames and the firelight, as built

`firelight.mp4`. The designer chose the filmed fire, strongly smudged, with sliders. `shaders/fire.gdshader` draws the hearth and all five candles, each on one flat sheet; `flame.gdshader` is retired. Page **Flames**: flicker and its speed, smudge, drawn out upward, ghosting, how far the ghosts lag, size, fullness, white heart, see-through, specks, glow. Night's fire is amber (`fire` ab6cdd, `fire_deep` 5936b6 in look.json, before the film turns all colours).

The hearth now gives light of its own colour, `firelit()` in `wood.gdshaderinc`, reckoned from where the fire burns: three broken steps of warmth on whatever is turned to it, the kettle lit from below and its shadow on the wall, the bars' shadows over the stones, all moving with the flames. It costs one short sum for each point of the back room and no lamp. Page **Air**: Firelight, How far it reaches.

## The hearth worked over

`hearth-before-after.jpg`, `hearth.mp4`. Brick, stone, cast iron and ash are no longer ruled, which made them look like boards, but pecked with the point of the graver (`pecked()`); the marks keep their place on the thing and their size on the screen. The back is laid in real bricks; soot blackens the throat and rises in a plume up the front (`smoked()`). The fireback is cast iron with a rope border, crown, rose and lilies. Each coal is let fall where the heap is lowest and lies on those beneath (house.gd fire()); they burn from within, cooler and ashy above (`coals()`). Ash and cinders lie below the basket.

`hearth-night.jpg`: in the hearth's own view no lamp but the fire gives light (day.gd `by_fire`); the bricks outside are darker, stand 3 cm or so proud of sunk mortar and catch the light on their upper edges; embers have two colours (Embers; Embers, hottest) and a dial (Embers glow). In the evening the fire dies down with the light (plate.burning 0.2) and is banked with the last candle (0.1): no flames, red embers, and the room dims with it.

`night-doorway.jpg`: the room behind sinks at night no deeper than the shop's own dark (wood.gdshaderinc `firelit()`), and no candle lights the ash, so the embers show red from the shop too.

`night-door.jpg`: as evening comes the door to the hearth room is shut (day.gd `shut_door()`), with a creak and a knock, and the last candle is all the light there is; it opens in the morning. The hearth's own view passes through it. The sheets on the lines in that room hang in its shade (sheet.gdshader). Bricks have the graver's lines again (`struck()`): short broken strokes, level on two bricks in three and aslant on the rest, so that they do not run together like grain.

## Colours of 1647: a mock-up, not in the game

`mock-1647.jpg`; its settings are `mock-1647-look.json`, and the lines that give each wood its own age `mock-1647-shader.txt` (wood.gdshader, before the bricks). One colour of wood cannot do it: beams smoked dark brown; the boarded wall, never treated, gone grey-brown; the press (oak, dated 1598, oiled and handled for fifty years) mid brown; tables, case frames and stool pale; the floor trodden grey; boxwood yellow; walls limewashed; paper cream; type dull lead grey. Moxon calls for well-seasoned oak for a press. Sources found: limewash and silver-grey oak, and black paint mainly Victorian (National Trust, Lavenham Guildhall; Building Conservation). The ages and shades of the single things are judgement, not record. Moxon's own text could not be opened from here.

Now in the panel: Start: yours, saved, 1647, red, blue, other. The files are godot/data/look.json (yours), look-saved.json (the designer's own as of 30 December 2026: never write over it), look-1647.json. The ages of the woods are a dial, Texture: Each wood its own age (`k_ages`, 0 in every other look). `look-1647.jpg`: day and night.

## The last candle

Under two seconds: it leans, flares and goes out; the dark comes in on it by true distance (air.gdshader `closing`), walls first, the stone last; then only the red wick, its smoke and the banked fire down the edge of the shut door (snuffed.gdshader, over the film, so that black is black); then nothing. The sill itself is hidden by the paper bench from every place tried. `last-candle.jpg`. Moonlight at the window is kept for the nights with a dream: not built yet.

`mock-dark-wood.jpg`: the designer's own day with old dark brown wood, a picture only: wood_lit 7a4f34, wood_half 4a2d20, wood_dim 24160f, ash 4d3c32, gold 9a6a42.

`mock-black-oak.jpg`: the same with near-black oak, after the user's photograph of old presses; its settings are `mock-black-oak-look.json`, its ages of the woods `mock-black-oak-shader.txt` (the floor and back wall lifted). Wood this dark needs near-black lines and shadows: navy ones come out brighter than the wood. A picture only.

In the panel as "oak": godot/data/look-oak.json, day and night. Two dials came with it, both 0 in every other look: Sheen on the wood (`k_sheen`), and Floor, back wall lighter (`k_lift`). `look-oak.jpg`: day and night.

## Planned: the player chooses the colours (the user's idea, 30 December 2026)

As in Return of the Obra Dinn: a few finished looks in the player's settings, the designer's own first, with others such as 1647 and black oak beside it. The sliders stay private to the designer. To settle first: how it sits with the weekly colour change (perhaps the weekly tint belongs to the designer's look alone, or can be turned off), and whether every look must be readable on every card. Not built.

The user's ruling, 31 December 2026: whether there is a weekly colour change at all is open, and may prove unnecessary; the dreams are the place for bold colour. Nothing is to be built for the weekly change until the user takes it up.

**The user, 30 December 2026:** the weekly colour change is put off, and may not be needed at all. The dreams are the place for bold colour. So the shop keeps one look, and each dream may have colours of its own, with the moonlight at the window leading into it.

Black oak's night is one tint, olive green, at the user's wish: made the way the designer's own night is, with pale blues and navy turned all together (hue −174, warmth 0.85), so that the cards turn with the room. The hue dial ends at ±180.

Since then the user has set black oak's day and night themselves (31 December 2026); look-oak.json holds it, and `look-oak.jpg` shows the version before. When the last candle goes out, the wick keeps the candle's own colour, and the light at the door the embers' (`Looks.filmed`), in every look; before it was always red.

**Cards and sheets for black oak, pictures only:** `mock-oak-cards-day.jpg`, `mock-oak-cards-night.jpg` (left as they are, right the proposal: ivory paper, brown-black ink, brass headings, near-black bars, a double rule; at night the same in olive), `mock-oak-cards-dark.jpg` (dark boards with pale words: would need the sheets to have a paper of their own, for they are cut from the cards'). Values: `mock-oak-cards.json`, A and B.

**Built at the user's word:** the ivory cards belong to black oak (look-oak.json, headings darker than in the picture: 643a13). In the panel a look kept as a file (yours, saved, 1647, oak) now brings its cards along; red and blue leave them alone; the cards' half has an "oak" of its own. `oak-cards.jpg`.

31 December: the designer set the ivory paper by hand (by day; the night's cards are still the ones proposed). **The pool of light on the stone at close work is put out** (day.gd `close_light` 0; 1 brings it back), in every look: `stone-light.jpg`, before and after. **Warm stone, a picture only:** `mock-warm-stone.jpg`: in wood.gdshaderinc, kind 31, `c = dot(c, vec3(0.3, 0.59, 0.11)) * vec3(1.15, 0.985, 0.86)` before the clouds are laid in; it touches nothing but the stone.
The same from the room: `mock-warm-stone-room.jpg`.

**Decided, 31 December 2026: the stone stays cool.** Warmed, its shaded part looks like wood. The pictures are kept; nothing of it is in the game.

## The printing gone over, 31 December 2026

Filmed frame by frame (`design printing`, PART=lockup, ink, pull, hang; run with --fixed-fps 10) and mended:
- one candle stands by the press (day.gd PRESS_LAMP) and one by the stone (composer.gd STONE_LAMP), where the light once went along with the eye; the one by the stone is higher, so a raised mallet no longer darkens half of it (`printing-light.jpg`);
- mallet, planing-block, shooting-stick and knife keep their colour in and out of the sun (`carried`);
- the sun stands still while one works and goes on at the counter;
- grain, glow and blur keep one strength through the inking, the pull and the reading;
- the frisket turned the wrong way, through the tympan, and blinked as it settled;
- the sheet comes off the heap, once from nowhere; the tympan opens without haste; the printed sheet comes from the press into your hands;
- one leans in to the pull more gently; the copies are lifted on to the line, all on one paper, where they broke up into specks on four.
`design steady` tests all this.

The same day: black oak's night cards are its day cards in all but colour; second paper e3c8b0 by day (yours and black oak); the hearthstones have the mason's strokes, soot and drifted ash, and are cooler; a candle warms the wood softly, where it painted a speckled patch (`hearth-candle.jpg`: below, before and after).

Then more candlelight on the oak (it was too muted): it reaches further down the wood, and dark wood takes more of it than light wood does.

31 December, morning: the designer's own look takes black oak's olive night, with much more candlelight (1.043); the violet night before it is still in "saved". Black oak's night has the same.

31 December: black oak, day and night, is the standard the game opens with (Looks.FIRST); yours, saved, 1647, red and blue are kept in the panel. The sun on the floor was a scatter of white dots that hid the boards; on wood it is now a wash of light with the lines and joints seen through it, and the window's middle bar throws its shadow across floor and stone (`sun-patch.jpg`).

## How things move, 31 December 2026
`godot/scripts/motion.gd` holds the shared movements; `day.gd` says what is done with them.
- **Carried**: a thing is taken up before it travels, trails the hand a little, and is set down last. The forme is raised by one edge, carried in one path across the shop with the eye following it, let down on its far edge and then flat.
- **Shadows in the air**: what is carried by the stone or to the press throws no hard shadow, only a soft one under it, wider and paler the higher it is (`softshade.gdshader`). At rest it has its own shadow again. The tympan, frisket and bar throw none, since they swing close by the candle and blackened half the shop.
- **Mallet**: swung from the wrist, strikes with its face, springs back. A tap to find the shooting stick, then the blow.
- **Paper** bends (`Motion.bend`), only ever towards the side it is seen from, never into what lies behind it. Its engraved lines stay on the paper.
- **The delivered sheet** is the one off the tympan: it peels off, flies to you, stands exactly where the sheet on the glass will be, and the one fades into the other. From there it goes to the line itself; sent there early, it goes on from where it is in the air. The rest of the run comes up after it and swings till still.
- **On the line** a sheet hangs over the cord: 1.6 cm of its bare head goes down behind (`Motion.bend`, `over`), along the cord's own slope. It swings about the cord.
- **Pace**: the work runs at 1.18 of the times written in the code (`PACE`), and the last flights are shorter.
- **Cutting a block**: the block is set down with a knock. At each mark the knife, held like a pen, goes along the two longest edges of the drawing there; the gouge then pushes the waste out in five strokes, stepping over the lines that stay, away from the hand on one mark and across on the next. Shavings curl before the blade, spring off and lie about. At the end the block is tilted to the light, the dust is blown off, and it goes to the forme. About two seconds a mark.
- **The drawing stays black** on the wood that is left standing, since it is drawn there in ink; the waste sinks away light around it.

## Liquids and windows

- **What a wet thing sees** (`shaders/mirror.gdshaderinc`): the shop as a plain box with its pale walls, posts, three windows and flames. Ink, water and night glass all throw back this one room, so their lights move as the eye moves.
- **Ink** (`shaders/ink.gdshader`): the ink on the slab has thickness, worked out in the shader (`thick`): a store in the corner, a worked-out middle, drops beside it, a broken dry film at its edge. Each dab of the balls leaves a print (`Shop.print_ink`) that runs together again in about seven seconds. The same skin covers the balls' faces, the pot and the brayer.
- **Water** (`shaders/water.gdshader`): dark, ruled across in fine lines that give with the swell; the room lies on it. Lye is browner and duller.
- **Glass** (`shaders/pane.gdshader`): small panes in lead, each with its own tilt, tint and waves, now and then the thick middle of the disc; roofs and a church tower break from pane to pane. The panes are sized so that whole and half ones fill each light. At night the glass is dark with a little of the room on it. No moon: that is kept for dream nights.
- **The paper window** is made of spoiled sheets, oiled, with their print showing through the wrong way about.
- **The dip**: when the balls take up ink the eye bends over the block (`VIEWS.dip`), with the window beyond it so that the ink glints, and goes back with the balls.

## Old wood and black iron

- **The engraved lines stay straight** (the designer's ruling, 31 December 2026). A first version bent the grain round drawn knots and drew cracks over it; it was taken out again (last in commit "the press's shape").
- Age is in the model instead (`joiner.gd`): `splits()` cuts real grooves along the faces of stout timber, from the ends or in the middle, their far side black; `knocks()` takes bits off the edges. Both follow from the timber's seed, so they never move. `whole = true` keeps a timber from them.
- What the shader still does (`wear`, "Old wood: tones, grime, shine"): each timber its own tone, dirt where they meet, the window lying cold on them at a slant. No lines are touched.
- Forged iron (stuff 23) is black with small hard lights and a little rust; 23.3 is iron that hands keep bright; 21.3 the turned handles.

## Black oak's evening

- Its night colours used to be purples turned green by "Turn all colours" (-160.2 degrees), so the evening came through purple. Each has been given the green it came out as, and the turn is 0. "Yours" and "saved" still use the turn at night.

## Light that colours things (B built)

light-room.jpg and light-press.jpg: now; A quiet; B as in the photographs; C as B, with the lantern on the press lit. Cold day from the three windows lies on every face turned to them, candles and hearth warm what is near, the boards throw brown light up, the patch of sun throws warm light round it, and polish shows the windows cold. `light-mockup.py <copy of the game> AMT GLOSS LANTERN` puts it into a copy of the game's wood shader; that was the mock-up.

The hanging lantern in the middle of the room gave no light and is gone; the one on the cap of the press stays.

**As built** (light-built.jpg, light-panel.png): `shaders/cast.gdshaderinc`, one function `cast()` used by wood, sheets, ink, water, type and blocks, so all take the same light. The panel has a page "Tints": On and Off, how much altogether, and the cold, the warm, what the floor gives back and the windows in the polish each by themselves. On in the standard look by day, at the designer's own quiet strength (31 December: 0.27 altogether, warm 0.15, cold 0.66, floor 0.39, polish 0.85; in look-oak.json); off at night and in every other look, where the page can put it on. The warm colours are made from the look's own "Candlelight" and "Fire, its edges". The deepest shade is left alone: the film rounds dark colours to a few steps, and a little light there breaks into red and green patches. The stone takes only 0.6 of it, to stay the cool stone that was chosen.

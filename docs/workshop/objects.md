# Everything in the shop, 2026-12-29

73 kinds of thing, 148 single pieces. Not counted: printed sheets, loose letters, wood chips, quills, nails.
To be gone through and improved one group at a time (designer, 2026-12-29). Tick each when done.
Pictures of every corner: `tests/day.gd`, mode `design things`.

**Press (7 kinds, 9 pieces).** 1 frame; 2 screw, bar and platen; 3 carriage and coffin; 4 tympan and frisket; 5 footboard; 6 braces (3); 7 stay for the frisket.
**Ink (5, 6).** 8 ink table and its ink; 9 ink balls (2); 10 brayer; 11 slice; 12 oil pot.
**Paper (7, 20).** 13 paper bench; 14 heaps (2); 15 wetting bench and trough; 16 damp heap; 17 wrapped reams (12); 18 drying lines (2); 19 peel.
**Type (5, 9).** 20 type case and frame; 21 spare cases (3); 22 composing-stick; 23 galley; 24 leaning chases (3).
**Stone (13, 43).** 25 stone and frame; 26 forme; 27 mallet; 28 planing-block; 29 shooting-stick; 30 spare quoins (7); 31 gravers (2); 32 bodkin; 33 second stick; 34 ball of cord; 35 clay pipe; 36 furniture under the stone (16); 37 old blocks (9).
**Washing (5, 5).** 38 wash trough; 39 brush; 40 sponge; 41 cloth; 42 bucket.
**Household (16, 22).** 43 stool; 44 tankards (3); 45 loaf; 46 knife; 47 casks (4); 48 jug on the cask; 49 broom; 50 waste basket; 51 shoes (2); 52 apron; 53 hat; 54 coat; 55 coil of cord; 56 inky rag; 57 shears; 58 lantern.
**Shelves (7, 20).** 59 shelves (3); 60 bottles (3); 61 inkhorn; 62 quill jar; 63 books (9); 64 candle-box; 65 jugs (2).
**Light (5, 11).** 66 candles (6); 67 candle stands (2); 68 leaded window; 69 sun window; 70 paper window.
**Building (3, 3).** 71 floor; 72 walls and posts; 73 beams and ceiling.

## Done
- **2026-12-30, the troughs (15, 38 to 42, and 67 by the wash trough), in the designer's own look.** `scripts/troughs.gd`, `shaders/water.gdshader`. Both troughs are lined with stained sheet lead, nailed over the rim, with iron at the corners. Water is water: dark, thin glints, candles and the sun window seen in it, and it stirs. Wetting bench: three boards on splayed legs, a dipper, a pail, paper boards and the weight stone. Wash trough: plug, lead spout, slop pail, jug of lye, sponge, linen cloth, a proper brush. Leather bucket: seam, rim, rings. Candle stand: turned pillar on three feet. Pictures: `design troughs`.

- **2026-12-30, the type (20 to 24, and the second stand of 67).** `scripts/cases.gd`. Capitals (98 equal boxes) above and small letters (boxes of many sizes, the lay only roughly after English cases) below, each on its own slope; loose type in every box, one box empty; iron stick with a line in it; galley with a page tied in cord; written copy on a visorum with its cross-stick; three cases in the rack, one drawn out; galley with a slice; thick iron chases, one without a cross-bar. New stuffs in look(): 22 sheet lead, 23 wrought iron, 24 used type. The old great stick of the first game is hidden, not deleted. Pictures: `design cases`.

- **2026-12-30, the household and the shelves (43 to 65).** `scripts/household.gd`. The stool has splayed, wedged legs; on it a pewter tankard with its lid up, half a round loaf with a slice cut, cheese and a knife. Casks have bowed staves, iron hoops and a head of boards; one lies in a cradle with a tap and a pan. Stoneware jugs with a bearded face (greybeards). Apron with bib, neck loop, strings and the marks of inky hands; sugar-loaf hat; coat with sleeves, white cuffs, band and buttons; latchet shoes; birch broom. Books with ribs and clasps, standing, lying and leaning; case-bottles, cut quills, a candle box. Curved brackets. `Household.skin` and `sleeve` make soft shapes for later use. Test and pictures: `design house`.

- **2026-12-30, the room (66 to 73) with a hearth, an open door and a chair.** `scripts/house.gd`. The designer asked for an open door through to another room, and for some brick. Brick hearth and chimney in the left wall (timber houses in London had chimneys of brick; wooden ones were forbidden): oak beam and shelf, fireback, firedogs, lye kettle on a ratchet, tongs, bellows, split logs; the shoes dry before it. Living fire: eleven leaves, a light of its own, a quiet crackle (`art/sound/fire_loop.wav`, made from noise); it burns by day and evening and is banked with the last candle. Oak plank door on strap hinges, open to a back room with a lit window, table, jug, plates, onions and herbs. Joined chair by the fire. Lead lattices end at their frames. Posts and beams with worn edges, pegged. Floor: nails, wear, ink by the press. Fallen plaster shows brick low on the front wall. New stuffs in look(): 25 brick, 26 fire, 27 shop floor. Moved: coat beside the door, paper shelf to the front wall, brace, reams, three places for nailed sheets. Pictures: `design building`.

## What looks wrong or weak now
- 45: the loaf shows rings, as if turned on a lathe. 47: cask tops are drawn like a wheel; they should be boards.
- 51: the shoes are blocks. 52, 54: apron and coat are the same shape: no strings, no sleeves.
- 59: the shelf brackets vanish against the wall. 63: the books on the front shelf have no pages.
- 67: candle stands are a plank on a post. 68: the lead bars stick out past the frame.
- 71: the floor is clean: no ink stains by the press, no wear at the stone.
- Missing: a door; a hearth, though at night "you bank the fire"; a chair or bench to sit on.

## Where we stopped (2026-12-29): parked while the look is redesigned
The order proposed, one group at a time, with pictures after each:
1. DONE: wetting trough and wash trough (15, 38 to 42).
2. DONE. Type: capitals and small letters in two cases, thicker chases (20 to 24).
3. DONE. Household and shelves (43 to 65).
4. DONE. Windows, candle stands, floor and walls (66 to 73), with the missing door, hearth and seat.
5. Stone bench and tools (25 to 37).
6. Paper, ink and press (1 to 14, 16 to 19): in the best state, so last.
After that: the Devil's dream, beginning with pictures of the 3D Devil alone (docs/dream/).
- **2026-12-30, the room again, laid out after Moxon.** The designer asked whether the shop made sense; Moxon (1683) and the Plantin house in Antwerp gave the answers. The paper window now stands to the left of the type cases, because he wants the compositor's light from the left hand; the bookshelf took its place over the cases. The wash trough is in the front corner with a stone gully through the wall; the wetting bench stands along the front wall; the coat is clear of both and the apron hangs by the trough. The back room is no longer a kitchen but where proofs are read and sheets dry. A street door, shut, is in the front wall. The hearth was built anew: mouth 125 by 114 cm with slanting sides, single worn bricks round it, a pared and scorched oak beam, hearthstones, flames cut in curling tongues (`shaders/flame.gdshader`). On its shelf one plate and the tankard. The bare brick patch in the plaster is gone. Places of trough and bench are `Shop.WASH` and `Shop.WET`; the shader's CANDLES must follow them.
- **The sheet on the chimney.** Not a framed Bosse: a French copperplate in a frame would be odd in a jobbing shop. Instead "The World turn'd upside down" (London, for John Smith, 1647), title-leaf from `assets/sources/pop-upsidedown.jpg`, nailed up. Click it at the counter to look closely.
- **2026-12-30, the hearth moved to the back room, with a brick arch.** The designer liked a photograph of an old pub hearth, and missed the dark wooden wall that set off the press. So the hearth now stands on the far wall of the back room, in line with the open door, and the shop's left wall is dark boards again. From the photograph: a low arch of two rows of bricks on end, uneven sooty bricks laid one by one in rough pale mortar, a long dark shelf, a pan on a nail, a bare hook, an iron basket (plain bars) of sea-coal in place of logs. Left out as later or a pub's: stoneware bottles, kettle, scuttle, fender. `House.hearth()` is drawn in the shop's old place and set back by `House.BEYOND`; the shader's hearth centre in `heat()` and `plate.hearth` are absolute and must follow. The back room's window, proof table and bench went to its side wall. The pamphlet leaf is nailed to the dark wall.
- Brick, burnt brick, mortar, fire and its edges have colours of their own in the look panel (page Colours, view "hearth"). Settings from before this are given the mixtures of wood, plaster and candlelight used until then (`Looks.hearthside`).
- **Softer plaster (designer, 2026-12-30: "still very harsh and contrasty").** Its three tones now run into each other, its shade is lighter and its lines paler, all by one slider, "Plaster shades softly" (page Light, begins at 60). The shadows cast by the sun and the lamp have softer edges everywhere.

- **2026-12-30, paper, ink and press (1 to 14, 16 to 19): the overhaul's last group.** The shapes were good; what they are made of was not, for iron, stone, leather and skin were all drawn as wood. New stuffs in look(): 32 parchment and coarse wrapping paper, 33 tanned leather, 34 wet ink, 35 the sheepskin of the ink balls (black creeps up it). `shop.gd` now has worn iron (spindle, bar, crank), brass (the nut), boxwood handles, vellum, ink, marble. Press: brass nut, marble bed, "1598" and scratched lines on the head, a compass-drawn flower on the near cheek against witches (both invented). Tympan of skin tacked to its frame, points on screwed plates, a frisket of rounded iron with a thumb-piece. Ink table: marble slab, wet ink, an ink pot, oil jug and board beneath. Candles in iron pans, guttered. Reams wrapped in coarse paper with folded ends and a knot. The black marks on the coffin are notches now. Pictures: `design press`, `design pressing`.
- **The dim side (designer: the pamphlet and the coat's linen "should be darker").** `dusky()` in wood.gdshaderinc: pale things by the boarded wall sink into its gloom, and clear as one steps up to them.
- **Marble (designer: "some kind of wavy marble pattern rather than just straight lines").** `marbled` in wood.gdshaderinc bends the engraved lines into eddies; pale forking veins are laid over them, because waves alone looked like wood grain. On the bench slab, the press bed and the ink slab.
- **Full dark (designer).** When the last candle is out the screen fades to black (`darken()` in day.gd) and rises again on the morning or the dream.

- **2026-12-30, the stone bench and tools (25 to 37), after Moxon.** `scripts/stone.gd` (moved out of shop.gd and clutter.gd). A slab of grey Purbeck marble, clouded, veined and inky (new stuff 31 in look()), on an oak table with turned legs, pegged joints and three drawers on each long side; one stands open with printers' flowers in it. Forme: wrought-iron chase, worn furniture, wedges with rounded edges (their places are unchanged). Beech mallet with beaten faces and a wedged handle; dressing-block of pear-tree with finger hollows; shooting-stick, "a perfect wedge" of box; the cutter's knife with a boxwood handle. Five gravers and gouges in a leather roll, a bodkin, an iron stick with a line in it, a wound ball of page-cord, a clay pipe, spare quoins. Beneath: furniture sorted by length, two letter-boards with a page tied up. By the wall: a pile of old blocks, three standing with their inked faces out (comet, whale, sun; `inked` in block.gdshader). Test and pictures: `design stone`.

## The press and the other wooden things: plan (1, 2, 3 and 5 built, 4 proposed)

From the designer's photographs of the old presses in Antwerp, set beside ours:

1. **Wood** (one change for everything of wood): grain that swims round knots in place of even ruling; long cracks along it; end grain; edges worn round and polished; dark grease where hands go; every timber its own tone.
2. **Iron**: dark, with hard small glints. Ours is nearly white, and the spindle looks bandaged.
3. **The press's shape**: mouldings run down the cheeks; the head cracked and hung in iron straps with square nuts; the till bowed; plates and rivets on the coffin's corners, stout hinges, winged nuts on the tympan; wedges stacked in the cheeks; heavier braces to the ceiling; a lantern on the cap.
4. **The furniture** in the same way: ink table, benches, case stands, stools, shelves.
5. **Life**: under the pull the head lifts a hair, the cheeks give, the cords tighten, a little dust falls, the wood creaks.

**Step 3 as built** (`shop.gd`, pictures in press-shape.jpg): mouldings with dark grooves down the front and outer sides of the cheeks; two iron straps round the cracked head, drawn up by square nuts; the till sagging in the middle; winter and till come through the cheeks on pairs of folding wedges; riveted plates on the coffin's corners, knuckled hinges, two winged nuts each side of the tympan (outside the platen: tested in `water_work()`); thicker braces, and one more from the near cheek to a beam; a horn lantern on the cap, mostly hidden by a beam from the room view. Turned posts and bent pieces now have the old wood too; mouldings keep straight lines, for wild grain drowned them.

**Step 5 as built**: the head and the two cheeks are pieces of their own (`shop.head`, `shop.cheeks`), moved by `shop.strain()`. `give()` in day.gd lets them follow the force of the pull like a stiff spring: at the full pull the head is 7.5 mm up and the cheeks lean 0.17 degrees apart; let go, they spring a little too far and settle, with a low creak. When the pull comes home, dust falls from the cap and the joints of the head (`shaken.gdshader`, gone in about 3 s). The view of the pull was tilted up, for the head was out of the picture. The cords were left alone: the platen hangs in them, so a pull would slacken them, not tighten them.

# The Devil's dream, as a film (2026-12-31; approved by the designer. Scenes 1 to 5 are built, 6 to 10 are not)

The designer's own points are marked (D). They replace what devil-brief.md says on the same matter: no three versions of the chase, no steeple height, no steering by the lane alone.

**Rules**
- One chase, whatever words were printed (D). Only the inflammatory sheet has the last scene (D).
- He is not as tall as a steeple (D). Proposed: 3.5 m, his horns at the upper windows, so that he has to stoop under the jetties and cannot stand upright in the shop.
- Free movement: W A S D and the mouse (D).
- The whole street in extreme perspective (D).
- The cut-outs that jump out: the designer doubts them. Proposed: drop them all.

**Scenes**
1. *The sheet.* All its words melt away but "Look behind thee" and the woodcut (D). It is torn and gone, and the street is there (D).
2. *The street, empty.* Moon, no wind, your own breath. Far off, one lit doorway: yours.
3. *The noise.* Something ghastly behind you (D). Proposed: a goat's cry, slowed, that turns into the groan of your own press.
4. *The turn.* The eye turns by itself, rushes in on his face and back, and turns again (D). Proposed: he stands quite still, and only as the eye reaches him does his head tip to one side.
5. *Run.* You have control (D). His steps, his breath. The moon is behind him, so his shadow falls past you up the street: it grows as he gains, and you need not look back to know.
6. *The quiet.* Halfway, at the bend, his steps stop. Behind you, nobody. Then he comes out of an alley, close by.
7. *The last stretch.* "Look behind thee" on every wall, larger and larger. The street draws out as you run, and the door seems to go away from you.
8. *The door.* Into the real workshop, and you bolt the door behind you (D). A blow. Another; the bolt jumps. Claws feel along the gap under the door. Then nothing.
9. *Plain and sensational:* the candle burns quietly. You breathe out. You wake.
10. *Inflammatory:* the same quiet. Then he comes out from behind the press, bent under the beams (D). The candle goes out.

**If he catches you in the street:** a claw across the eye, dark, and you wake.

## As built (godot/scripts/dream.gd; pictures: street.jpg)
- The street is a stage in false perspective: 12 m broad and towering where you stand, under 5 m broad and small at your own door. Every house bows over it and is wrung a little.
- The moon stands low behind him and keeps behind him as the street turns, so his shadow always runs before him. The houses throw none on the road; only he does, and the casks and carts.
- 3.5 m tall, first seen 14 m off. The cry is made in code, a slowed bleat, with the press's own groan under it.
- Casks and carts stand fast: you go round them, he goes through them.
- A clean run gets home in about 36 seconds with him some 6 m behind; standing still, or not minding the bends, he has you.
- Where the browser will not hold the mouse, moving it to the edge of the window goes on turning you.
- The door still only shuts, for now: scenes 6 to 10 come next. All three sheets have the same dream; the inflammatory one will have scene 10.
- He is first seen sideways on, in the very pose of the woodcut (the designer's wish). Only his head comes round to you, then tips; then he breaks out of the picture and runs.

## Changed by the designer after the first playing
- The sheet says only BEHIND THEE. The ink comes loose, draws together into beads, runs, and spreads out into the new words (threshold.gd `gather`, drops.gdshader); the woodcut stays.
- The eye turns as soon as the cry is heard.
- He has no light in his eyes, and his feet are solid black. His arms are held before him as in the print; he strikes only within reach. When he moves, the ink he is made of drags after him in dry streaks; standing still he is clean.
- The street is built of the shop's own stuffs (its plaster, its split and knocked oak) and lit like it: pools of light, and gloom between. Cobbles with faint joints, no gutter. Behind him it turns away, and low fog there has caught the moon, so he is seen black against it. The moon stands high and has no rim.
- A little light goes with you; what gives it is never seen. Casks and carts come up out of the gloom.
- A few householders' lanterns burn along the way, and each goes out as he comes to it.
- The houses (dream.gd `HOUSES`, `house`): eleven narrow fronts of 3.1 to 4.5 m, two to four storeys, then drawn out of true by the dream; the street is 10.6 m wide where you start and 4.8 m at your door. Most are close-studded after the Staple Inn in Holborn, three are braced across after the gatehouse of St Bartholomew's (the designer's photographs), one has ovals worked in its plaster, one is plain. Square and canted bays, windows in bands, steep gables filled with lights, moulded and toothed cornices, carved brackets. Four are shops, shuttered and barred; the rest are dwellings. First pattern: the etchings in J. T. Smith, *Antiquities of London and its Environs*, 1791 to 1800 (archive.org, antiquitiesoflon00smit_2, images 28, 44, 70, 82, 88, 94, 192).
- Shop signs (sun, moon, crown, key) were tried and taken down; `sign` in `HOUSES` hangs them out again.
- Glass, tiles and bricks are drawn in street.gdshaderinc (`quarries`, `courses`); far houses are simpler ones with the same windows.
- The Devil's editor (F2, The Devil): page Walk has arms before him, apart, hands bent, and "Moon behind"; page Hide has how far the ink smears.

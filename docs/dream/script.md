# The Devil's dream, as a film (2026-12-31; approved by the designer. All ten scenes are built; where the scenes below differ from “As it stands now” at the end, the end is right)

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
- Casks and carts stand fast: you go round them, he goes through them.
- A clean run gets home in about 36 seconds with him some 6 m behind; standing still, or not minding the bends, he has you.
- Where the browser will not hold the mouse, moving it to the edge of the window goes on turning you.
- He is first seen sideways on, in the very pose of the woodcut (the designer's wish). Only his head comes round to you, then tips; then he breaks out of the picture and runs.

## Changed by the designer after the first playing
- The eye turns as soon as the cry is heard.
- His feet are solid black. His arms are held before him as in the print; he strikes only within reach. When he moves, the ink he is made of drags after him in dry streaks; standing still he is clean.
- The street is built of the shop's own stuffs (its plaster, its split and knocked oak) and lit like it: pools of light, and gloom between. Cobbles with faint joints, no gutter. Behind him it turns away, and low fog there has caught the moon, so he is seen black against it. The moon stands high and has no rim.
- A little light goes with you; what gives it is never seen. Casks and carts come up out of the gloom.
- Shop signs (sun, moon, crown, key) were tried and taken down; `sign` in `HOUSES` hangs them out again.
- Glass, tiles and bricks are drawn in street.gdshaderinc (`quarries`, `courses`); far houses are simpler ones with the same windows.
- The Devil's editor (F2, The Devil): page Walk has arms before him, apart, hands bent, and "Moon behind"; page Hide has how far the ink smears.

## As it stands now (2027-01-01, the designer's second round; dream.gd, refuge.gd)
- *His size:* a man's, 2.05 m to the tips of his horns (D). First seen 11 m off. The cry is made in code, a slowed bleat, with the press's own groan under it.
- *The words* (proposed): BEHIND THEE is gone (D). The sheet now says HE WALKETH ABOUT, and past the middle of the street the sheets on the walls say SEEKING WHOM HE MAY DEVOUR (1 Peter 5:8, King James). `Threshold.WORDS`, `LATER`. The ink gathers, runs and spreads into them; the woodcut stays.
- *His shadow* (D): the light comes from lower than the moon is drawn (`LOW`), so that a man's shadow runs out about 11 m before him and lies past your feet as he gains.
- *No quiet any more* (D, third round): the last of the alley is gone. His steps never stop, he never vanishes, and he is behind you from the first step to the door. He goes round casks and carts (`his_way`) and knocks nothing over (D).
- *The last stretch:* the street draws out and the door seems to get away from you, as before (D). Sheets grow from 1 m to 3 m.
- *Sharp and soft* (`look_sharp`): what the eye is fixed on is sharp. Light in the run, stronger again at the end and in the shop (D).
- *Film* (D): in the whole dream the picture is darker, its grain coarser and the dark closer round the edges (`dreaming` in film.gdshader); what the eye sweeps past is drawn out along its path (`Plate.sweep`, `stir` in air.gdshader). The daytime shop is untouched.
- *His shape* is the designer's of 2027-01-01 (data/devil.json): thinner arms, close black fur, more stoop, more smear, and light in his eyes again.
- *Fog:* thicker at a distance, and low fog that lies and drifts on the stones (`low_fog` in street.gdshaderinc).
- *The houses* (`HOUSES`): eighteen makes, 1.5 to 3.1 m wide, narrower than any real house (D); two to five floors. Close studs, herring-bone, lozenges, braces, lapped boards, brick between timbers, hung tiles, worked and plain plaster; gables of every pitch, two stepped in brick, two open galleries, hoists, shutters, four makes of door. No lanterns (D). First patterns: Staple Inn and St Bartholomew's gatehouse (the designer's photographs); J. T. Smith, *Antiquities of London and its Environs*, 1791 to 1800 (archive.org, antiquitiesoflon00smit_2).
- *The printing-house* (`own_house`): doorcase with carved head and hood, two long lit windows with sheets drying in them, canted bay over the door, lozenge framing, jettied garret, two stacks.
- *The ending* (D, third round; refuge.gd, all times at its head): it plays by itself, and neither keys nor mouse do anything. The street melts into the shop; you turn as the door falls to and the bar goes up; you back away from it, between the trough and the press; three blows; he wails behind the door, and his steps and a second wail go off down the street. Nothing fades meanwhile. The paper bench is taken away for the dream, as it would stand in your way.
- *Plain and sensational:* it stays still, and grows dark slowly. "He is gone."
- *Inflammatory, how he comes out* (D, fourth round): not the walk, but a movement of his own (`emerge`, `KEYS`, `STEPS` in refuge.gd). He stands in the passage behind the press; a claw takes hold of the hind-post; he leans his head out past it, on one side, and looks; he draws himself round it, rises, and comes up to you with both claws out.
- *He passes through nothing* (D): the test `refuge` cuts the shop into cubes of 3 cm and puts some 4,800 points of his skin to them, seven times a second; no more than the tips of his hair may touch. The passage is z -108 to -64, and open from x 54 on.
- *The end of it* (D, fourth round): the picture turns into flowing colours, then inside out, then black from the rim in, and his voice is drawn out with it. All of it is the designer's to set: pages Trip and Dark of the dream suite, under the scene "behind the press"; they play only the ending, over and over. It is made in film.gdshader (e_*, end_*, inv_*, blk_*) by DreamLook.trip.
- *Nothing abrupt* (D): the test `refuge` measures the eye sixty times a second, and fails if it ever changes its pace with a jerk.
- *His own shadow* (D; shade.gd): he is drawn once more from where the light stands, and what hides the light is taken out of the grey drawing, so the graver cuts it as black. Sharp at his feet, softer farther off. He has a mesh of his own for it (`devil_flat.gdshader`, render layer 3).
- *Ghosts and waves* (D): a little of the last moment hangs in the picture (`trail.gdshader`), and the whole of it sways as through water or old glass (film.gdshader).
- Tests: `dream`, `refuge`, `refuge plain`, `refuge sensational`, `chase`.

## The suite for the looks of the dreams (D; dream_suite.gd, dream_look.gd)
- F2, then Dreams; or #dreams at the end of the page's address. Every panel has the same head now: Shop, Cards, Dreams, Devil, Move, Close.
- A real dream runs beside the panel, one scene over and over. Scenes: the street, his face, the last stretch, the barred door, from behind the press. Each has its own set, and the dream passes softly from one to the next.
- Pages: Film, Eye, Light, Colours. Settings live in data/dream.json once the designer has given them; until then the first values stand in `DreamLook.DIALS`.
- A new dream: a line in `DreamLook.DREAMS`, and its scenes get the same pages at once. The preview itself (`go`, `ended`) is written for the Devil's dream and has to be told how to play a new one.
- Hidden, with the rest of the look panel, before the game is given to anyone.

**His head (D, fourth round):** nothing on it is white but his eyes; the lines of horn, muzzle and mouth are black with the rest (`head_white` in the Devil's suite, page Hide, brings them back). The pupils and the rims of his eyes waver, as cut by hand.

**To the very end (D, fifth round):** the designer's own settings of the ending are in data/dream.json. He no longer stops before you: from 28.7 s his approach is stretched or pressed to fit whatever length the suite gives the ending (`Refuge.beat`), and he comes nearer until it is black. (For one round he snatched at you with his claws as well: too wild, taken out.) He smears less here than in the street.

**The street through the door (sixth round):** while the door stands open the last stretch of the street is set before the doorstep (`Dream.street_at_door`), with its own moon, and he runs up it; when the door is to, it is taken away. The door falls at 2.75 s, so that there is time to see it. In the shaders `street` = 2 means: only what lies beyond the door is out of doors.

**Pace (fifth round):** most of the time of a picture goes into the engraved surfaces, not the dream's effects. So: no `discard` in wood.gdshader (ash has its own, wood_ash); rims 4 times smoothed on the desktop too, not 8; the moon's shadow in two layers; your own lamp throws shadows only of him and of what stands in the road (`Dream.NEAR`); all the dream's shaders are made ready while the game loads. `Pace` watches the speed and lowers the hidden fineness by a step if it stays under 46 pictures a second; F3 shows the speed and which graphics card draws. To measure: PART=cost WHERE=shop, street or press in tests/day.gd.

The bar is flung across in half a second and crashes into its hooks (`Refuge.barred`): a thud, a jolt, the leaf shakes, the bar leaps once. At the beginning of the dream his head no longer turns or tips as the eye rushes in on him: he stands as in the print, and only his jaw falls open.

**How he emerges, and the suite for it (D, sixth round; move_suite.gd, moves.gd):** his right hand comes down upon the ball of the press's hind-post and he draws himself out by it, while the left is stretched out over the window; it no longer points at you. Each hand can be laid in a place and a direction of the room, whatever the arm does (`lie_l`, `lie_r` in devil.gd).
- The suite is the fifth tab, "Moves" (F2). A line of moments lies under the picture; at each is told where he stands and what his hands, body and face do, and the game finds the way from one to the next. Hold still and draw the rings in the picture: L and R are his hands, the bare one is he himself. "As you dream it" or "Walk round him" (what stands before him is cut away); "Clear view" takes the dream's dark and ink off. Moments can be added, taken out, come sooner or later.
- It is kept in the browser. "Copy the settings" gives the text that goes into data/moves.json; without that file he moves as `Refuge.KEYS` has it. Whatever is made there, he still comes on until it is black (`Refuge.beat`), and the test that he passes through nothing in the shop goes over the movement kept with the game, from when he is out.
- *The barred door:* the street behind him goes down into a dim mist and then the dark (`swallowed` in street.gdshaderinc), so that he stands before it as a black shape. The second Devil there was the ink of his own smear, left hanging when one came from another scene in the suite; `Refuge.begin` now wipes it away.
- *Since then (D):* the movement is the designer's own, in data/moves.json (17 moments): he creeps out low, head on one side, the left arm feeling ahead below the window. Kept exactly as it was made. Behind the press his elbow and hands go through a rail and the wall: that cannot be seen from where you stand, and does not matter (D); the test looks for collisions only once he is out (25.6 s).

**He is not seen clearly until the end (D, 2027-01-02):** there is no close-up of his face any more. At the cry the eye turns and only draws a little nearer (about 2 m, slowly, `NEARER` in dream.gd), and he stays a small black shape in the fog, not quite sharp. When he catches you in the street the end is the same as at the press (D): the flowing colours, inside out, then black, with the press ending's own settings (pages Trip and Dark), while he comes on as a black shape, never quite sharp (`Dream.take`). What hunts you is first seen whole when he climbs out from behind the press, in the inflammatory dream. The suite's scene "His face" is now "The look back".

**Looking back on the run (D, 2027-01-02):** the fog behind you closes in as you turn your head (`look_back()`, `BEHIND` in dream.gd), and he is a dark shape in it, without lines or eyes until he is little more than a metre off.

**The door (D, 2027-01-02):** he is not seen as it closes. There is the street, the fog and his breath, and nobody in it.

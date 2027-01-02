# How Abraham Bosse builds tone with line: short rulebook for the engraver

**[M]** measured on scans (tools/measure.py, numbers in measurements.json). **[E]** by eye on enlarged crops. **[T]** Bosse's own book. **[S]** my suggestion, not a fact about Bosse.
Five prints: Printers 1642, Sculptor 1642, Touch c.1638, Pastry Shop c.1632-33, Visiting the Prisoners (undated in source). See SOURCES.md.

## Main findings
1. **Two manners.** In Printers and Sculptor almost every surface, even the blackest floor shadow, is ONE set of parallel lines that swell. In the other three, darks are crossed. The choice is not simply by date. For the game use the single-set manner: it is his own picture of a print shop, and has nothing crossing that could beat. [E; S]
2. **Each plane has its own line direction; the change of direction is the edge.** Often no contour is drawn there (crops contour_wallcorner, post_table_dark, ceiling_beams). [E]
3. **Shadow does not move the lines.** The same lines run from light into shadow and swell within about one spacing (contour_press_base). [E]
4. **Spacing hardly changes, width does the work.** Spacing stays within about 0.13-0.23% of picture width while ink goes from 12% to 93%. [M]
5. **His rooms are middle grey.** Truly bare areas are 0-3% of the picture; average ink 51-61% (4 prints). [M] The shepherd's open sky is not typical of his rooms.

## Scale
Base pitch **P = 0.16% of picture width**, about 600 lines across [M]. That is 2 px at 1280 px: not drawable. At the agreed 5 px minimum the screen is an enlarged detail, about 40% of a plate. So keep his RATIOS and scale contours to match. [S]

| Place | % of width [M] | ratio to P |
|---|---|---|
| floor at back wall | 0.134, 0.143 | 0.85-0.9 |
| walls | 0.155-0.166 | 1 |
| mid floor | 0.166, 0.169 | 1.05 |
| shaded wall or post | 0.180, 0.168 | 1.1 |
| strongly lit post, window reveal, pier | 0.214, 0.228, 0.221 | 1.35-1.4 |
| front floor | 0.203-0.233 | 1.3-1.45 |

Lit planes: wider spacing AND thinner lines. The floor spacing grows only about 1.7 times from back to front [M], less than evenly spaced lines in true perspective would [E], so screen-steady spacing suits him.

## Tone scale, single set (line width / spacing) [M]
Average-tone estimate, with threshold estimate in brackets; the truth lies between.
lightest worked plane 0.12-0.14 (0-0.05) | light 0.26-0.33 (0.18-0.24) | light-middle 0.35-0.46 (0.17-0.32) | middle 0.55 (0.43) | dark 0.77-0.82 (0.71-0.76) | darkest 0.91-0.93 (0.90-0.97).
The darkest still shows broken paper slits. Solid black only in narrow strips. Line edges slightly rough, but no sketchy wobble [E].

## Crossing (optional)
- Bosse's model plate (Traicté 1645, plate 4; crops text_plate4_whole, text_plate4_crossings) shows three crossed patches. Angle between the two sets: **24, 26 and 31 degrees**, both sets at nearly equal pitch [M]. This is the lozenge of the shepherd.
- In the prints: cloth about 27 degrees (Touch) [M]; walls 90 degrees; floor shadows 66 degrees (Prisoners) [M].
- Second set raised a wall from ink 0.37 to 0.70 (Prisoners) [M]. Crossed patches start near 0.5 [M]; the limit is by eye.
- At a shadow's edge the first set runs on; the second stops in a fringe of free tips about one pitch long (to_floor_edge, pr_floor) [E].
- **Moire warning:** a third set appears in the blackest floor shadows of Touch, and there the print itself shows a coarse beat of larger and smaller white dots (to_turned_leg, to_floor_edge) [E]. Avoid three sets. [S]

## Materials (pitch and ink [M]; the rest [E])

| | Direction | Ink light to dark | Second set | Ends | Paper left |
|---|---|---|---|---|---|
| **Plaster wall** | back wall one straight set, horizontal or vertical; side wall toward the vanishing point | 0.37-0.56; window wall 0.78; lit reveal 0.14 | none; else at 90 degrees in shadow | run edge to edge, cut square | 44-63%; reveal 86% |
| **Plank floor** | always horizontal; seams are thin ruled lines over it to the vanishing point | lit 0.12-0.30, further back 0.35-0.54, shade 0.82 | none; else about 66 degrees | front strip: lines thin, break, fade out | 70-88% lit |
| **Squared wood** | front face straight across, side face another direction; braces along their length or across | lit 0.33, beam side 0.48, underside 0.60, shade 0.77 | none | cut square; dark strip on shadow side only | 67% to 23% |
| **Rough planks** | along the grain, lines broken into dashes; double dark seams; nail = small circle with dark crescent (pa_planks) | 0.2-0.4 [E] | only in gaps | broken | 60-80% [E] |
| **Turned wood** | ALONG the axis; roundness by width: hair at the light, touching at the dark; mouldings 2-3 thin curves | 0 to 1 across one leg; mean 0.66-0.70 | none | bare strip near the light side (Touch leg) | about a third |
| **Barrel** (none measured) [S] | along the staves, as turned wood; hoops as thin curved pairs | 0.15 to 0.95 | none | narrow bare strip near the light | |
| **Iron** | rings round the form plus meridians (to_andiron) | 0 at highlight, 0.86, 0.93 | about 90 degrees over most of the ball | fine tapers into a small hard highlight | 7-14% outside the highlight |
| **Dark cloth** | across or along the fold, curving with it | 0.65-0.86; hollows merge to black | none in 1642; else 27-67 degrees | lines continue, gap opens on the fold's crest | 14-35% |
| **White linen** | short strokes, hard at the fold, tapering out (pa_cloth_white) | 0.03-0.19 | none | taper to a hair | 80-97% |
| **Cast shadow** | the lines of the surface it falls on | 0.82-0.93 | none in 1642 | blunt stair-step edge, no outline | 7-18% |

Briefly [E]: skin, curved rings round the limb, bare on the lit side, shade 0.46 [M]. Paper sheets, bare or a few hair lines; they read white because the wall behind is 0.55. Flame, bare with a few flicks, dark crossed around it. Window panes bare. Distance: slightly closer, thinner lines and less contrast.

**Contour** [E]: thin, sometimes broken, about the weight of a middle hatch line; heavier on the shadow side, often missing on the lit side and where two hatch directions already meet. Widths about 0.3-0.5 P light side, up to 1 P dark side.

## Bosse's own rules [T]
Page 24 and plate 4 checked on the page image; other lines from the machine-read text, spelling repaired. English: Faithorne 1662, machine-read.
- Only three lines, straight or curved: even; thick at one end; thickest in the middle.
- Shade is "but a reiteration of the same strokes close one to another"; crossing too, "jusques à une nuict" (up to a night).
- He faults Merian because his hatch ends finish "fort à coup" (very abruptly); toward the light they should be "plus déliée & perdue" (finer and lost). That concerns shading on a form; at plane edges his own lines are cut square.
- The aim is lines "bien nets & bien fermes" (clean and firm), as if cut with a burin.
- Light parts and distances: fine points, little pressure. Shadows: press firmly.
- I found no number for spacing or crossing angle in the hatching passages; I did not read the whole book.

## Rooms on the page
- **Light** enters from a tall window at the left in Printers and Sculptor. The window wall is dark (0.78 [M]), the reveal beside the pane very light (0.14 [M]): dark bar, bright bar, dark bar, the way into the picture.
- **Back wall** parallel to the picture, one even middle grey with little gradient. It makes white sheets, shirts and faces shine. It is not blank: joints, cracks and posts are short strokes or local thickening along the hatch lines, hardly outlined (bricks, sc_wall_back).
- **Side wall** facing the window is a step lighter (0.46 against 0.56 [M]).
- **Floor**: middle tone at the back; one broad, flat, nearly black shadow band under the main object or figures (0.91-0.93 [M]); then a bright front strip (0.12-0.26 [M]). Band and strip anchor the picture.
- **Shadows** lie long and flat, away from the window, with clean straight edges.
- **Corners**: darker furniture at near left and right frames a paler centre; the press stands frontal and pale against the grey wall.
- **Ceiling**: beams in middle tone (0.48-0.60 [M]), side and underside in different directions.
- **Tone by area [M]**, share under 20% / 20-60% / over 60% ink: Printers 4 / 45 / 51; Sculptor 8 / 59 / 34; Touch 6 / 40 / 54; Pastry Shop 14 / 29 / 57. The first two are the calmer, greyer model.

## First test [S]
Wall: one set, pitch P, ink 0.40-0.55, no outline. Floor: horizontal set, 0.9 P far to 1.4 P near, ink 0.45 far to 0.2 near, thin seams. Barrel: along the staves, 0.15 to 0.95. Shadow: widen the SAME lines to 0.9, hard edge. Only if it looks flat, cross iron and dark cloth, two sets at most.

## Limits
Scans are about 3,560-3,780 px wide: pitch 4.5-8 px, thin lines 1-2 px. I judge pitch good to a few percent, ink of thin lines to about 0.1. One hand-picked patch per place. Width is taken between the outer engraved borders, so for prints with ornamental frames the inner picture's pitch is about 10% larger.

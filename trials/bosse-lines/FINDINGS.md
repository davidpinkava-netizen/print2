# Our impression against Bosse's: ten differences, worst first
Pairs: ours left, Bosse right, line spacing brought roughly equal. **[M]** measured on one hand-picked patch (m.py, m2.py), **[E]** by eye, **[S]** my suggested value. "Pitch" = distance between neighbouring lines. "Ink" = share of a patch covered. Ours pitch is 4.2-7 px, Bosse's scans 5-8 px, so ratios compare fairly. Scans soften thin lines a little.

## 1. The shadow weave is a zigzag, not two sets of lines (pair_01: press shadow / Touch, under chair)
- **Bosse:** you can follow each line of both sets right through; what is left is rows of small, short paper dots. The sets stand well apart: 66 deg (Touch floor), 63 (Prisoners floor), 53 (Winter floor), about 90 on walls (Prisoners, Pastry) [M]. Only his model plate shows 24-31 deg [M, rulebook].
- **Ours:** mostly 19-24 deg, down to about 10 (one patch 36) [M]. The paper gaps become long slivers, the two sets fuse into a chain of feathers, and neither line can be followed. This is the strongest computer sign.
- **Build:** turn the second set to **60 deg** from the first on floors and flat wood, **90 deg** on plaster walls; keep 27-30 deg only for cloth and leather. Never under 25. Same pitch, or 1.1 times the first. Combine by taking the darker of the two, each with its own width; do not let one set bend, shift or cut the other. At 60 deg a gap is about 1.2 pitches long instead of 2.7 at 22 deg (geometry).

## 2. Cast shadows end in long saw teeth (pair_02: ink table shadow / Touch floor)
- **Bosse:** the floor's own lines run on, unbroken, from light into shadow and thicken there. Only the second set stops, in a neat fringe about 1 pitch long, following a clean shadow edge.
- **Ours:** both sets swell and die together as fat spikes about 3-4 pitches long [E]; on walls the lit-side lines all but vanish, so the spikes hang in empty paper.
- **Build:** first set: never remove it at a shadow edge; only change its width, over about 1 pitch. Second set: sharpen the shadow value before use, `s2 = clamp((s-0.5)/(fwidth(s)*pitch_px*1.0)+0.5, 0, 1)`, and end each line over 1 pitch at most. Change 1 also shortens the teeth by itself.

## 3. Black shadow beside bare paper, with no middle greys (pair_03: pull / Printers 1642)
Local tone, averaged over about 3 pitches [M]:

| Share of picture | nearly bare (<0.1) | light 0.1-0.3 | middle 0.3-0.6 | dark >0.6 | average ink |
|---|---|---|---|---|---|
| ours, 4 views | 19-37% | 27-36% | 14-27% | 11-27% | 0.25-0.36 |
| Bosse, 4 rooms | 1-4% | 14-35% | 26-51% | 21-36% | 0.41-0.52 |

- **Build:** give every wall and wood surface a floor of tone. Lit plaster 0.30, turned-away plaster 0.45; lit wood 0.25, side faces 0.45-0.55; floor 0.30 lit [S, from rulebook]. Keep only paper sheets, flame, window panes and small highlights bare. Reach 0.55 by widening ONE set; start the second set only above that, beginning as a thin line.

## 4. Round things are striped, not round (pair_04: ink ball / fire-dog in Touch)
- **Bosse:** ink across the ball from light to dark side: 0.45, 0.73, 0.71, 0.85, 0.91; turned leg 0.13, 0.06, 0.36, 0.63, 0.90 [M]. Rings taper to nothing at a small bare highlight; a second set along the form thickens the dark side.
- **Ours:** ink ball 0.48, 0.50, 0.49, 0.49, 0.56; broom 0.28, 0.27, 0.27, 0.29, 0.39 [M]. Rings of one width, then a thick black crescent as an edge (likely part of what the designer dislikes).
- **Build:** drive ring width by the light on the smooth normal: line/pitch from 0.05 at the highlight to 0.85 at the dark side, down to 0 inside a highlight about 10-15% of the width. Above 0.55 add lines along the form, about 90 deg to the rings. Remove the black crescent on round forms.

## 5. Lines in the light are pale, dotted and doubled (pair_05: bed end / press base in Printers)
- **Bosse:** a light line is thin but still full black ink and unbroken. Peak ink of light-area lines (middle value) 0.75-1.0 [M]. Plane edges usually have no outline: the change of hatch makes the edge.
- **Ours:** wall lines peak at only 0.12-0.21 [M]: grey pencil. Edges are two faint dotted grey strokes side by side, like a sketch.
- **Build:** make lines lighter by making them thinner, not greyer: smallest width about 1 px at 0.8 ink or more [S]. Below that, drop every second whole line, or end the line with a taper; never fade a set to grey. Contour: ONE stroke, 1 px on the light side, 1.5 px on the shadow side; leave it out where both sides already carry hatching. No dots, no second stroke.

## 6. The barrel is drawn as a grid (pair_06: barrel / turned leg, Printers)
- **Bosse:** turned and long round wood is lined ALONG its length, dark sides and lighter middle, with 2-3 curved lines only at mouldings. (No Bosse barrel was found; this is inferred from his turned wood.)
- **Ours:** sparse level rings crossed by stave joints; ink by fifths 0.11, 0.20, 0.18, 0.11, 0.20 [M]: no roundness, looks like bricks.
- **Build:** barrel, broom handle and tool handles: hatch along the axis, width by light as in 4. Hoops: curved lines on the hoop only. Stave joints: one line of that same set made 1.5 times wider.

## 7. Solid black is flat with white specks (pair_07: inked type / floor shadow, Printers)
- **Bosse:** his blacks stay made of lines: ink 0.75-0.77, with 8-11% clear paper slits [M].
- **Ours:** 0.97 ink, 1% paper [M], and the light comes as loose one-pixel dots that read as noise and may sparkle in motion.
- **Build:** cap widening at 0.88 of the pitch, so a slit of 0.7-1 px remains, broken along its length into dashes of 5-15 px. Remove the pixel specks. True solid only in strips narrower than about 2 pitches.

## 8. Wall lines bunch, bend and vary (pair_08: back wall / back wall, Printers)
- **Bosse:** walls are ruled straight. Gap variation 0.09, narrowest to widest 5.0-6.8 px [M]. Cracks and joints are short local thickenings of the same lines.
- **Ours:** wall gap variation 0.26, from 3.8 to 10.8 px, with random heavier lines [M]. Our floor is already good (0.09-0.15).
- **Build:** take the wood-grain bend and random strength off plaster. Allow position error up to 0.08 pitch, over long waves (20 pitches or more), and width error up to 10%. Put character in as cracks: thicken 2-4 neighbouring lines by 1.5 times over 1-3 pitches.

## 9. Narrow faces and mouldings carry slanting barber stripes (pair_09: screw block / table edge, Printers)
- **Bosse:** a narrow edge has short strokes square across it, or a few lines along it.
- **Ours:** diagonal strokes turning into chevrons at the corners [E].
- **Build:** on squared parts lock hatch direction to the part's own axes: 0 or 90 deg to its long edge, never diagonal. On faces under about 6 pitches wide use square-across strokes, one direction per face.

## 10. Paper looks like screen cloth (pair_10: wall / Sculptor, front floor)
- **Bosse:** clean paper with very faint, irregular grain; dark lines a touch rough at the edge.
- **Ours:** an even screen-aligned weave, soft diagonal cloud bands, and small grey square flecks [E].
- **Build:** remove the square flecks and diagonal bands, cut the weave to a third, make the grain irregular. Roughen line edges by 0.15-0.25 px only, never enough to break a line [S].

# Already right: keep
1. **Floor lines:** even, firm, properly black (gap variation 0.09-0.15, peak ink 0.82-0.85 [M]; Bosse 0.06-0.17 and 0.88), with thin seams ruled over them.
2. **Direction turns with the plane:** wall, floor, post and beam each have their own, so shapes read without heavy outlines.
3. **Fineness:** 4-7 px spacing in the wide view gives the density of a real print detail. Do not coarsen it; keep it even.

# Limits
Still pictures only, so nothing here is a finding about shimmer. Wider crossing must be tested in motion, though it should beat less than near-parallel sets. Do 1, 2 and 3 first: they change the impression most.

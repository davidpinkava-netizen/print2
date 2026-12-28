(Tried and taken out again on 2026-12-28: at screen size the extra marks looked like dirt and the shadows lost weight. The code is in the commit before.)

# What changed (project: engraver3/godot)
base/ and shaders_before/ hold the files as they were. The live files are in godot/; build.py, cuts.txt and engrave.txt are the pieces wood.gdshaderinc was put together from and can be thrown away.

## Shaders (replace all of godot/shaders/)
- edge.gdshader: the blue channel now also holds how hemmed-in a place is (0 to 0.6; 1.0 is still a crease), found with 16 looks in the depth picture. `near_by`, `far_by`: reach in metres. Outline threshold 0.014 to 0.030, was 0.02 to 0.04, against dotted contours.
- wood.gdshaderinc: `look()` reads the grey picture once per pixel; `want()` gives the ink for a light; `part()` shares it between the two sets; `drawn()` ends the lines; `cuts()` rules one set; `contour()` leaves the sliver of paper. `lit()` is gone. sheet() is untouched.
- wood, sheet and forme.gdshader: only the calls changed. sheet2d and print are untouched.

## How each task was done
1. Shadow ends: each line takes its light at its own middle, then looks along itself; if the shade begins further on it is drawn out to a point, each line at its own length, never over an outline. On bare paper the first set runs on thin and is lost. Near a shadow edge the set that runs along the edge leads (`swap`). A shadow too thin for lines is one stroke (`slim`).
2. Greys: lit = lo + side; a face turned from the candle = deep - 0.26; a cast shadow = deep - 0.14; up to + 0.32 where hemmed in, most 0.93. `cross_from` is now 0.42 on plaster and 0.47 on wood.
3. Contact: see 2. Reflected light: round things only, on the side furthest from the light (`back`).
4. Sliver: contour(), `both`: an outline with dark on both sides is paper instead of ink.
5. Marks: flicks and dots are the next finer lines showing early, so they stay on the object and grow into whole lines as one comes near. Cracks, knots and lifted lines are fixed to the object.
6. Wood.CUT in wood.gd: a mixture per material; `cut = "iron"` picks one, anything the thing sets itself wins. New parameters: knots, breaks, crazed, polish, dots, twist.
My guesses, not measured from Bosse: all sizes and frequencies of knots, cracks, dots and breaks; the rope twist; the reflected light amounts.

## Edits in scripts, exactly
### scripts/wood.gd
```diff
@@ -13,0 +14,11 @@
+## How each material is cut. A thing names its cut; whatever it sets itself comes first.
+const CUT := {
+	wood = {cross_from = 0.47, knots = 0.25, breaks = 0.22, dots = 0.3, smoke = 0.10},
+	iron = {polish = 0.35, dots = 0.0, turn = 1.57, smoke = 0.0},
+	leather = {polish = 0.10, dots = 0.8, turn = 1.0},
+	rope = {twist = 1.0, dots = 0.0, lo = 0.12, side = 0.45},
+	cloth = {dots = 0.6, turn = 0.5, smoke = 0.12},
+	plaster = {cross_from = 0.42, crazed = 1.0, cracks = 0.08, dots = 0.35, turn = 1.57},
+	paper = {dots = 0.0, smoke = 0.02, turn = 0.6},
+}
+
@@ -14,0 +26 @@
+	if o.has("cut"): o = o.merged(CUT[o.cut])
@@ -17 +29 @@
-	for k in ["tone", "ang", "wob", "glow", "grain", "open_at", "solid_at", "seed", "wrap", "pieces", "turn", "lo", "cross_from", "side", "deep", "cracks", "smoke", "loose", "axial"]:
+	for k in ["tone", "ang", "wob", "glow", "grain", "open_at", "solid_at", "seed", "wrap", "pieces", "turn", "lo", "cross_from", "side", "deep", "cracks", "smoke", "loose", "axial", "knots", "breaks", "crazed", "polish", "dots", "twist"]:
```
### scripts/shop.gd
```diff
@@ -12 +12 @@
-var iron: ShaderMaterial; var pale: ShaderMaterial; var leather: ShaderMaterial; var stone_m: ShaderMaterial
+var iron: ShaderMaterial; var pale: ShaderMaterial; var cord: ShaderMaterial; var leather: ShaderMaterial; var stone_m: ShaderMaterial
@@ -28,6 +28,7 @@
-	oak = Wood.mat({wood = true, tone = 0.8, wob = 0.5})
-	oak_v = Wood.mat({wood = true, tone = 0.8, wob = 0.5, seed = 3.0})
-	oak_d = Wood.mat({wood = true, tone = 0.5, lo = 0.36, wob = 0.5, seed = 5.0})
-	iron = Wood.mat({square = true, tone = 0.62, lo = 0.02, side = 0.75, turn = 1.57, wob = 0.05})
-	pale = Wood.mat({tone = 1.7, ang = 0.9, lo = -0.2, side = 0.0, turn = 0.6, wob = 0.1})
-	leather = Wood.mat({tone = 0.6, ang = 0.8, lo = -0.08, side = 0.95, turn = 0.5, wob = 0.1})
+	oak = Wood.mat({cut = "wood", wood = true, tone = 0.8, wob = 0.5})
+	oak_v = Wood.mat({cut = "wood", wood = true, tone = 0.8, wob = 0.5, seed = 3.0})
+	oak_d = Wood.mat({cut = "wood", wood = true, tone = 0.5, lo = 0.36, wob = 0.5, seed = 5.0})
+	iron = Wood.mat({cut = "iron", square = true, tone = 0.62, lo = 0.02, side = 0.75, turn = 1.57, wob = 0.05})
+	pale = Wood.mat({cut = "paper", tone = 1.7, ang = 0.9, lo = -0.2, side = 0.0, turn = 0.6, wob = 0.1})
+	leather = Wood.mat({cut = "leather", tone = 0.6, ang = 0.8, lo = -0.08, side = 0.95, turn = 0.5, wob = 0.1})
+	cord = Wood.mat({cut = "rope", tone = 1.2})
@@ -40 +41 @@
-static func plaster() -> ShaderMaterial: return Wood.mat({tone = 0.9, wob = 0.22, lo = -0.12, side = 0.18, deep = 0.80, open_at = 0.72, loose = 1.2, turn = 1.57, cracks = 0.08, smoke = 0.26})
+static func plaster() -> ShaderMaterial: return Wood.mat({cut = "plaster", tone = 0.9, wob = 0.22, lo = -0.12, side = 0.18, deep = 0.80, open_at = 0.72, loose = 1.2, turn = 1.57, cracks = 0.08, smoke = 0.26})
@@ -74 +75 @@
-	Wood.box(p, w, 3, d, Wood.mat({tone = 0.62, wob = 0.2, grain = 6, pieces = 26.0, lo = 0.28, side = 0.10, turn = -1.3}), x, -1.5, z, false)
+	Wood.box(p, w, 3, d, Wood.mat({cut = "wood", tone = 0.62, wob = 0.2, grain = 6, pieces = 26.0, lo = 0.28, side = 0.10, turn = -1.3}), x, -1.5, z, false)
@@ -137 +138 @@
-			for k in 3: Wood.tube(platen, [Vector3(s * (10.0 + k * 0.3), 100, t * (8.0 + k * 0.4)), Vector3(s * 16.0, 91.6, t * (8.6 + k * 0.4))], 0.2, pale, 5)
+			for k in 3: Wood.tube(platen, [Vector3(s * (10.0 + k * 0.3), 100, t * (8.0 + k * 0.4)), Vector3(s * 16.0, 91.6, t * (8.6 + k * 0.4))], 0.2, cord, 5)
@@ -201 +202 @@
-	var f := Wood.mat({wood = true, tone = 0.8})
+	var f := Wood.mat({cut = "wood", wood = true, tone = 0.8})
@@ -267 +268 @@
-	var fw := Wood.mat({wood = true, tone = 0.5, wob = 0.4})
+	var fw := Wood.mat({cut = "wood", wood = true, tone = 0.5, wob = 0.4})
@@ -295 +296 @@
-	quire_ink = Wood.mat({tone = 1.9, ang = 0.8, wob = 0.1, lo = -0.15, side = 0.2, turn = 0.6})
+	quire_ink = Wood.mat({cut = "paper", tone = 1.9, ang = 0.8, wob = 0.1, lo = -0.15, side = 0.2, turn = 0.6})
@@ -315 +316 @@
-		Wood.tube(line_g, [Vector3(-230, 214, z), Vector3(50, 208, z), Vector3(338, 214, z)], 0.45, pale, 6)
+		Wood.tube(line_g, [Vector3(-230, 214, z), Vector3(50, 208, z), Vector3(338, 214, z)], 0.45, cord, 6)
@@ -353 +354 @@
-	var cloth := Wood.mat({tone = 0.8, grain = 7, turn = 0.5, lo = 0.05, side = 0.6})
+	var cloth := Wood.mat({cut = "cloth", tone = 0.8, grain = 7, turn = 0.5, lo = 0.05, side = 0.6})
@@ -355 +356 @@
-	var felt := Wood.mat({tone = 0.45, lo = 0.2, side = 0.6, turn = 0.5, wob = 0.05})
+	var felt := Wood.mat({cut = "cloth", tone = 0.45, lo = 0.2, side = 0.6, turn = 0.5, wob = 0.05})
@@ -390 +391 @@
-	var hoop := Wood.mat({tone = 0.5, wob = 0.05, lo = 0.12, side = 0.70})
+	var hoop := Wood.mat({cut = "iron", tone = 0.5, wob = 0.05, lo = 0.12, side = 0.70})
```

## Numbers
Motion (99th percentile, sudden tone change), before -> after: push 0.0280 -> 0.0234; side 0.0140 -> 0.0187; orbit 0.0187 -> 0.0234; low 0.0140 -> 0.0187 (one step of the measure is 0.0047, so the last three are one step worse). Orbit and low were 14 frames.
Ink on hand-picked patches of pull.png (steps.py), before -> after:
lit wood (table side)  0.41 -> 0.39
floor lit              0.37 -> 0.42
cheek shaded side      0.79 -> 0.61
post in shadow         0.75 -> 0.62
wall shadow far        0.81 -> 0.70
wall shadow by post    0.73 -> 0.71
floor at wall          0.46 -> 0.57
under winter           0.63 -> 0.59
under rail             0.79 -> 0.78
mean 0.2857457597450846 0.2723158150434385

## Suggested, not done (plate.gd is outside my task)
Cord and broom shadows are beaded in the grey picture itself: the candle's shadow picture is too coarse. In Plate._init, after positional_shadow_atlas_size:
  for q in 2: lit_vp.set_positional_shadow_atlas_quadrant_subdiv(q, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
I tried it in a throwaway test: the cord's shadow became continuous. The broom's was still a little beaded. Cost on a real card not measured.

## Not good yet
- Cost on a graphics card is not measured. A shaded pixel now reads the grey picture up to about 80 times (about 13 before).
- Knots sit at the same places on pieces that share a material and size.
- Some cracks close into small loops.
- Average ink is a little lower than before and still well under Bosse's 0.41 to 0.52.

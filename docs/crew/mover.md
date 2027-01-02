# Mover: movement, touch, physics

**Keep:** the bar's three sounds (bite, knock, crack), the balls squashing at the touch, the paper sagging into the water.
**Verdict:** things have weight when the game moves them, less when the player does.
**The one best moment: the knock of the bar**, twice a sheet. Today it is only a sound and a nod of the camera; the bar slides straight through it.

"Measured": I ran the game's code without pictures. Lines are in `scripts/main.gd`.

## Findings

**1. The knock is not a stop. MUST, middling.** `tick_pull`, 692. Give the bar a wall. With x = want - 0.56:
- goal past the bite = x below 0.26; 0.26 up to x = 0.42 (hand moves on, bar stands); then 0.26 + (x - 0.42) × 0.9.
- rate 18 before the bite, 12 after; top speed 1.0 a second up to the knock, 0.4 beyond.
- `want` may reach 1.2, `pull` at most 1.0.

Measured: a full pull knocks about 0.23 s after the bite; hand positions 0.82 to 0.98 all rest on the knock; the crack needs a clear shove. At the knock, hold the bar dead 0.05 s and shake the press head 0.15 cm, gone in 0.12 s.

**2. The bar slips from under the hand. MUST, small.** `move_pull`, 670. The camera leans in at the bite, so one mouse spot comes to mean another place on the swing: at the knock, 5 degrees too far, handle 41 pixels off (measured). Add only the change, both ends read through the present camera: `want += place(mouse) - place(mouse - rel)`.

**3. The crank handle leaves the pointer. MUST, small.** 665. The hand's angle is read on the flat screen, but the crank is seen from the side: up to 48 degrees or 8 cm of carriage off within a turn (measured). Use the crank's own plane: `h = on_plane(c, Vector3.RIGHT)`, angle `atan2(h.y - c.y, h.z - c.z)`, c = `crank_at()`, then `roll(-change × 9.5)`, change wrapped to half a turn. Measured: no slip.

**4. Water has no drag, and a natural draw fails. MUST, small.** `tick_wet`, 460, 478. A draw of 1.5 s gives wetness 0.13, and 2.5 s gives 0.27; right is 0.30 to 0.72 (measured). Over water, let top speed fall 130 → 75 and rate 14 → 8, and double the soaking: 1.5 s gives about 0.31, 2.5 s 0.57, 4 s too wet, a snatch still too dry. Remember where the paper was gripped; now its middle slides to the pointer.

**5. Lifting the sheet is a film. MUST, middling.** `peel`, 760. Then 5 seconds of watching. Let the player drag up: the first 90 pixels lift 8 degrees, a sticky tick every 30; then it tears free, catches the hand in 0.18 s, and follows (330 pixels in all). Let go past half way and it opens; before, it falls back in 0.35 s. Last wait 1.4 → 0.6. Same hand for folding (`fold`, 610): past 45 degrees it falls by itself.

**6. The carriage runs past the marks. SHOULD, small.** 686. It coasts 6 cm at ordinary speed (measured); the marks forgive about 2, so it can print a blank band. Braking 9 → 20 gives 3 cm. Within 1.5 cm of a mark and under 20 cm a second, ease onto it at rate 10. The wheel jumps 1.6 cm in one frame: add 33 to `crank_v` instead.

**7. Things land like feathers, then thump. SHOULD, small.** `arc`, 248. They arrive at zero speed. In the height term use `v * (1 - v)`, not `e * (1 - e)`: a letter lands at 1.1 m a second. Letters hop 0.3 cm for 0.06 s. The forme stops dead in mid-air (421-426): make it one arc of 1.5 s.

**8. Ink balls: lost clicks and jumps. SHOULD, small.** 525-557. A click under 0.07 s gives no dab: finish every dab begun. Working the balls takes 0.25 s at 60 frames a second, 0.10 at 144 (measured): count the distance the balls really moved, × 0.03. Height and tilt jump between working and dabbing: ease over 0.08 s.

**9. The hung sheet is never seen moving. SHOULD, small.** `hang`, 880. Its 0.6 s rise is nearly over when it comes into view at 0.45 (measured). Start at 0.8 s, drop 4 cm onto the line in 0.15 s, then swing: tilt = 0.05 + 0.22 × e^(-2.2t) × cos(5.7t).

**10. Letters going back are not carried. SHOULD, small.** `press_back`, 950. Nothing follows the hand. Hang the letter 5 cm above the case, following at rate 22. In both case stages, lift a box's top letter 0.6 cm under the pointer.

**11. The sheet is glued to the pointer. SHOULD, small.** `tick_lay`, 600. Follow at rate 14, tilting up to 4 degrees with speed; on the click fall 1.7 cm in 0.12 s, sound at the touch.

**12. Presses during camera moves vanish. SHOULD, small.** 242. Up to 1.4 s of dead clicks. If the button is still down on arrival, act then.

## Take out
The camera's nod on dabs, folds and wedges. Move the thing struck; keep the nod for bite, knock and the forme landing.

## Unsure, not checked
Feel in a real hand; real frame rate; sound by ear. New values in 1 and 4 were tried only as numbers; those in 5 to 11 are mostly judgement.

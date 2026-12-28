# The joiner's notes
## Files
- godot/scripts/joiner.gd (new): the builders. timber (squared, worn, straying, sagging), cutout (board sawn to an outline), cornice (moulding mitred round four sides), turn (lathe), rod (forged bar, cord), strip (squared strip along a curve), worms (screw), nail, pin, eared nut. Still parts of one stuff become one mesh.
- godot/scripts/shop.gd: make_press rewritten; make_platen, make_bar, make_ink_table, ink_ball split from it; frame of make_tympan redone; peg() gone. Nothing else changed.
- wood.gd, shaders/, main.gd, trial.gd: not touched. Wood.moulding is now unused.
- tests: joiner (portraits; ../pics.sh <folder> [names]), clear (does anything poke through), count (triangles, building time).
## To merge
Copy joiner.gd and the tests; take make_press to the head of make_tympan from this shop.gd. Then run --import once (new class_name).
Existing Wood.mat({...}) calls keep their numbers; if the engraver changed one inside make_press or make_tympan, copy the number over: drum, crank handle, bar handle, screw, ball stocks, inky, pointer, black marks, tympan frame.
## For the engraver
- Straight timbers use the object's axes (grain 0-2) with uv.x = 9 on worn edges. All bent, forged, moulded and turned parts use grain 7, lines along uv.x, uv.y in cm across.
- Grain 7 has no "worn edge catches the light". Wish: some way to mark it there too.
- The shader passes from ruling one face to the next at weights 1 / 1.04 / 1.02 (engrave()). timber() puts a corner exactly there, or lines break up. If those weights change, change `weigh` in timber().
- Fine dotted lines beside some worn edges (cheeks, platen, plank): the last faint line on a strip that is nearly bare. The old chamfers had some; there are more now, because there are more worn edges.
- Materials wished for: whipcord; polished iron for the screw; sheepskin a little unlike the straps. Existing ones used meanwhile (pale, tone 1.2, leather). The head's mortise and the hose's slot use the solid black of the marks.
## Sources
- Moxon, Mechanick Exercises ... Printing, 1683, in the 1896 reprint: https://archive.org/details/moxonsmechanicke11896moxo (image 74: Plate 3, the old-fashioned press; 78: Plate 4, the new; 92: Plate 6; 105: Plate 8; 116: Plate 9; text pp. 37-74). Vol. 2, making the balls, pp. 306-310: https://archive.org/details/moxonsmechanicke21683moxo . Images from iiif.archive.org.
- After Stradanus, Impressio Librorum, Nova Reperta pl. 4, c. 1600, Metropolitan Museum: https://archive.org/details/mma_book_printers_shop_impressio_librorum_from_nova_reperta_plate_4_357632
- Encyclopedie, Imprimerie pl. XVI (18th century; only for the straps and frame): https://iiif.wellcomecollection.org/image/V0023770ER/info.json
- Bosse 1642 (scholar/scans/printers2.jpg): his way with timber only; a rolling press.
- Wikimedia Commons refused as too many requests; nothing taken from it.
## From the sources
Plate 3: plain cheeks and cap, bolts with eared nuts, the pinned head tenon, turned hind-posts with ball tops, corner stay on the floor, thin till, square wooden hose with a slot, swelling spindle eye, bowed bar with tapering handle, moulded platen corded to the hose, curved gallows, single stay, foot-step. Moxon's text: oak, pins, four worms to the screw, winter, ribs shod with iron, corner irons, pressed and nailed pleats of the balls, hollow stocks. Moxon omits the old press's sizes; the proportions follow his new-fashioned one, about a quarter larger to fit the game's bed.
## My guesses
The turned shape of the stay (Plate 3's looks plain, Plate 4's is twisted); the bar's catch as a wooden bracket (Plate 3 has an iron plate); straps going round in two bands; bead on the cheeks (Moxon gives it to the new press); wedges and cleats at the till; the whole ink table: Moxon has only a shelf on the press, but the game's table must stay where it is, so it is a joined table of the period with his ledge round it; 16 pleats to a ball.
Presses were usually braced to the ceiling. Left out: there are only 2 cm above the bolts.
## Numbers
Press, table and balls: 49,000 triangles, 9,800 before, so 39,200 added in the drawn copy (the light copy uses the same meshes again). Meshes in the shop 511, were 570. Building takes 0.33 s once at the start on this machine.
clear.tscn: only screw in nut, axle in sockets and hinges cross; the platen sinks 0.1-0.3 cm into the tympan's cloth at full pull (deliberate, about as before).

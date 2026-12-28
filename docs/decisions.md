# Decisions

My rulings on how the game should be. The debugging check follows these and never asks about them again. Newest additions at the bottom of each section.

## Look
- Strictly two colours, ink and paper, with a new pair each week. Week 1 is charcoal #33302c on cream #f0ebe1. Portraits are duotone.
- Fonts: UnifrakturCook and IM Fell English / IM Fell English SC. Blackletter only for the masthead and ballads.
- Roman for text; italic only for speech and titles; small caps for labels; bold only for figures.
- Nothing smaller than about 13px, except the footer.
- No frames round the sheet, pop-ups, windows or the job screen. No printer's flowers.
- All lines on the printed sheet (not text) come from source images.
- Customer portraits stay as they are. Customer tags are short. The main emblem stays 170px.
- Pop-up pictures: cheap English broadside-ballad cuts, one per pop-up.
- Unowned pieces use the dot (ghost) tint, except on the board, where they and unowned borders are flat solid black.
- Designs shown in the dark Saturday-night windows stay ink on paper, on a paper card.
- Images must be editable by me.
- Money is always written £1 4s 6d, in lower case, never "4S".
- Dashed means not yours, not available or missing; solid means yours, ready or chosen. A button you can press is never dashed, one you can't is never solid.
- One kind of thing has one look: cards, tags, panels, and "bought", "new" and "selected" look the same on every screen.
- Similar screens keep the same parts in the same places: figure, woodcut, scene and book jobs share one layout.
- Old scans are cleaned of library stamps, page numbers and shelf marks; lettering that is part of the original cut stays (like "Vinegar Tom").
- No modern symbols for → and ✓: use period marks instead (a pointing hand ☞, words such as "done"). The middle dot · may stay.

## Motion
- Menus and screen changes are instant: no fades or slides.
- The board and its pieces move as smoothly as possible.
- No hovering type and no darkening of the board.
- No text fades on the main page.

## World
- Everything period-accurate for the 1640s.
- English witches are hanged, not burned. Hanged figures are whole. Familiars are traditional.
- Characters are fictional.

## Honesty
- The game never lies to the player: every promise in the text matches the rules (prices, "next week, gone", "Not yet").
- Characters may exaggerate in their own voice (a salesman's "they will sell a lot"), as long as the facts shown beside it are true.
- Every greyed-out button says why, in the short line under it.
- Every change of money, stock or reputation is shown when it happens, and counted in the week it happens.

## Words
- The game's own text uses modern spelling; period spelling and the long s (ſ) appear only on the printed sheets.
- One name per thing: "woodcut" for the picture, "block" for the wood, and so on, the same everywhere.
- Percentages are always "in the hundred", never "%".
- No modern words or phrases in anyone's speech.

## Rules of play
- One pull stands for the whole run.
- Arrest ends the game, and debt bites.
- Everything collides.
- No job is offered that can't be finished before the season ends, and no random run can leave the player with no way out.
- Nothing is deleted from the game: unwanted pieces and pictures are marked retired, so they can come back.

## Screens and motion
- Desktop is the main target; narrow screens (down to about 740px) are kept tidy, and phones should not break.
- For players who ask their computer for reduced motion, the board's movements are shortened but stay smooth, never jumpy.

## How fixes are made
- Every fix gets a test, so the same mistake can't come back unnoticed.
- Visual fixes come with before and after screenshots in the report.
- Never change a portrait, a source picture or a character's words without asking, even to fix them.

## Settled 2026-12-27
- Printer's flowers are allowed on the printed sheets (Brandt's fleuron and flower borders), as period sheets used them. The no-flowers rule is only for the game's own frames, pop-ups and windows.
- Every character is a man or a woman (she:true in CHARACTERS for the women), and lines about them say he/she, him/her, his/her, never "their".
- No signature marks (A, A2) or catchwords on the pop-ups.
- A first game is not shielded from going broke, but the game warns plainly: on Friday and Saturday mornings when the purse won't cover Saturday night, and on a buy button when buying would leave too little for the rent.
- **No scrolling, ever (the designer's rule, restated 2026-12-27).** Nothing in the game scrolls: not the page, not a panel, not a pop-up, at any window size. When there is more than fits, in this order:
  1. the panel tightens its own spacing and text, never under 13px;
  2. a list pages, with ‹ 1 / 2 › arrows (the counter's offers, the order book, the Box, the job's choices);
  3. a pop-up shrinks its picture first, then its text;
  4. only as a last resort is a whole card drawn smaller, and never so far that its text falls under 13px.
  Nothing may be cut off or hidden: every button stays whole and clickable. Room is shared by priority: the offers at the counter take what they need, and the order book has the rest, at least its head, one job and its arrows (fixed after a play test found Mistress Rowe's card drawn at 86 in the hundred, 11px text, with its Accept cut off).
  Checked by tools/tests/no-scroll-jobs.js, no-scroll-results.js, counter-fit.js and playthrough.js (whole games, every screen: page or panel scrolling, text under 13px, buttons cut off).
- On the job screen, how the customer will take each text ("Mr Thorne will be pleased") sits in that text's banner, on the right.
- New pieces are found, not handed over: accepting a job adds nothing to your box. What it asks for is in Hans Brandt's stock (the Box of Designs has two sides, Your Box and Hans Brandt's Stock), among other designs, at most 24 of a kind, the same all week, with at least two for each thing a job you hold asks for. There you buy it, cut your own copy at your bench, or take it on approval to try on the job first.
- The "Asked for" line on the job screen shows a drawn tick or cross after each thing asked for (the user's ruling of 2026-12-27; this overrides "words, not ✓" for that line only). The marks are drawn in the week's ink, not taken from a font.
- Hans Brandt's own designs join his stock once he has shown them on a Saturday night, at the same price (half as much again, coin only). They can't be copied at your bench.
- The press room is retired: kept in the code, switched off even with ?press, until it's brought up to date.

## Parked or declined
- Wear on blocks from reuse: declined.
- Small imperfections on the printed sheet: parked for later.
- Still to choose from: proofing mistakes, inking and the pull, delivered aged-scan sheet, rest the float, edge-clip check, lock-up, pieces back to the box, dragging, keyboard, sounds, low ink shows, undo.

- **Familiars (2026-12-27):** the tag reads "a witch's familiar", and a creature alone never counts as a witch: a job that asks for a witch needs a witch figure.
- **Small selection buttons:** show only the name and, if not yours, "cut or buy" with the price; everything else is in the panel above once chosen.
- **New pieces past the artifact's 512 files:** sent inside data/woodcuts.js as data: URIs (tools/woodcuts/inline.js); the repository keeps plain PNGs.
- **Decorations at the start:** five to choose from (leafy tree, lopped tree, bush, tuft, flowering herb: ECONOMY.startDecor); every other is found in Hans Brandt's stock.
- **Brandt's stock cards stay faded;** only the chosen design's big preview shows it as it prints.
- **The picture is judged as a whole (2026-12-27):** against the subject (the tones of the job's texts). One piece per asked-for thing answers the job; everything else is an extra. Verdicts, shown on the job screen's tally with the pieces that caused them and repeated in the delivery report:
  - *plain*: nothing extra;
  - *just right*: up to three extras that suit (no tone, a matching tone, or the Devil's kin on a sheet about witches, familiars or the Devil): +3 in the hundred;
  - *lurid*: hot extras (heat 4 or more, or any on a plain or godly text): sells, makes talk, honest customers mind;
  - *overblown*: more than three extras: those past three sell nothing, and 5 in the hundred off;
  - *confusing*: any piece out of place (figure and head included): its sale is lost, 6 in the hundred off each, and the customer likes you less.
  Numbers in ECONOMY.judge.
- **Combos instead of overblown (2026-12-27):** enough of one kind on a sheet about it is a show of its own. *Witchery*: four or more imps, familiars or witches on a sheet asking for one (+10 in the hundred, +8 talk). *A menagerie*: three or more strange beasts on a wonder sheet (+8, +3 talk). Out-of-place pieces still make it confusing.
- **The note under the tally (2026-12-27):** first a one-line summary of the tally (what it pays, what's short, the picture's verdict, the talk, the head), then one sentence each for what the customer likes, would like and will mind.
- **Second batch of 2026-12-27:** eleven pieces (the Devil in a doublet, Father Time, a man at prayer, a swordsman, Cupid, a pig, a lean dog, a sea monster, a heartsease, a violet, grapes) and seven jobs that ask for them (n-cupid, n-pig, n-dog, n-time, n-prayer, n-seamonster, n-devilfair). The pig's and dog's outlines are drawn by hand (the floor runs through their legs). Spec: tools/woodcuts/batch-2026-12-27b.json.
- **Creatures batch (2026-12-27):** a turkey cock, a crowned eagle, a stag lying down, a leaping wolf, a hound, a running hare, a lion, and the pig-faced lady (Tannakin Skinker, 1639), with five jobs (n-pigface, n-hunt, n-eagle, n-wolf, n-lion). The old lion now carries the lion tag. The hound's outline is drawn by hand. Spec: tools/woodcuts/batch-2026-12-27c.json.
- **Hans Brandt's card is one button (2026-12-27):** "Look through his stock" opens his stock; the line under it says how many more pieces he can cut today. No collapsible list on the counter.
- **All three shop cards are buttons (2026-12-27):** Ezra Pell's opens a window with his price list and the standing order; the joiner's opens a window with the improvements and what each does; Hans Brandt's opens his stock. No collapsible lists on the counter. Test: tools/tests/shop-buttons.js.
- **The Dragon of Wantley and a dancing bear (2026-12-27):** cut roughly from tangled woodcuts, for the user to tidy in the cut editor; jobs n-dragon and n-bear. The bear performs in a yard on Bankside, since Parliament shut the bear garden in 1642.
- **Robin Goodfellow is a block job (2026-12-27):** n-goodfellow asks for the whole Robin Goodfellow block (the fairy ring is accepted at 60 in the hundred), as robin-goodfellow does, not a man and a familiar. Names in "Asked for" keep their capital (Robin Goodfellow, Doctor Dee, Nonsuch Palace).
- **Not every piece needs a job (2026-12-27):** borders, scenery and the quieter creatures (stag, badger, ram) stay as extras that earn through decoration and combos. Five pieces got jobs because they carry 1647: the turkey (Christmas abolished, n-turkey), the jug of ale (n-alehouse), the watchman's lantern (n-watch), a hare for the forbidden May games (n-maygames; the piping hare is Brandt's alone, so the job asks for any hare) and the sickle (n-reapers). Test: tools/tests/held-jobs.js.
- **Picture accuracy, weighed (2026-12-27):** replaces the flat 70-in-the-hundred-per-miss rule (ECONOMY.accuracy).
  - The subject (the first thing asked that isn't a setting, or a job's `subject`) costs most to leave out: 45 in the hundred; each other thing 80.
  - Exactness by customer: loose (Kit Barlow, Nathaniel Sly) 60 / 90; strict (picky customers, Alderman Fenner) 35 / 65. The note says which, and the subject is bold on the "Asked for" line.
  - Near enough: a wolf for a dog, a hound or wolf the other way, any woman for a witch, the sea monster for the dragon, a ram for a lamb, a Puritan preacher for the witch-finder. It counts as half a miss, shows a dashed tick and "(wolf, near enough)", isn't treated as an unasked extra, and only a strict customer minds it (goodwill).
  - Tag audit: the bellman counts as the watch, the black dogs and spaniel imp as dogs, the black hog as a pig, the hourglass as Time, the scholar's cap as a man's head; the ram is tagged. Backgrounds keep their setting tags only, since they can only be chosen on scene jobs.
  - Test: tools/tests/accuracy.js.
- **Artifact size (2026-12-27):** the artifact reached its 256 MiB limit. The 50 packed library sheets in the artifact were re-packed losslessly (jpegtran -optimize -progressive; every pixel checked identical), freeing 20 MiB. The repo keeps the originals. If it fills again, re-pack the same way rather than recompressing.
- **Familiars are their animals too (2026-12-27):** each familiar keeps "a witch's familiar" and also counts as its animal: the cats and the kitten imp as a cat, the toads as a toad, the ravens as a raven, the crow, the owl, the serpents, the coney imp as a coney, Newes as a polecat (with the hog as a pig and the black dogs as dogs). No job asks for these animals yet, so they're ready for future jobs. A familiar alone still never counts as a witch.
- **Jobs for the familiars as animals (2026-12-27):** Mistress Rowe's lost cat (n-cat), Kit Barlow's toad found alive in a stone (n-toadstone), Master Crane's raven on the steeple (n-raven), Tobias Ward's owl's warning (n-owl), and Kit Barlow's Sussex serpent, after the 1614 pamphlet of St Leonard's Forest (n-serpent; the dragon passes as near enough for a serpent).
- **Three decorations of your own; several pieces on approval at once (2026-12-27):** replaces "five decorations at the start". You take the shop owning a leafy tree, a bush and a tuft of plants (ECONOMY.startDecor, now in your parts); every other decoration is in Hans Brandt's stock. In his stock each piece not yet with you has a Choose button under it; the foot of the window lists what's chosen, with Clear and Take Them on Approval. Taken pieces go in your box, grey, until you buy or cut them. The one-piece On approval button in the detail panel stays. Test: tools/tests/approval-pick.js.
- **A windmill job (2026-12-27):** the windmill counts as a windmill; Tobias Ward's "The Miller's Golden Thumb" (n-windmill) asks for it. The rest of the scenery stays as decoration.
- **Hans Brandt cuts to order, one a day (2026-12-27):** you commission pieces from him rather than buying them ready-made: ECONOMY.brandtPerDay 1, cut the same day. Every button for his pieces and blocks says "Order" (his own Saturday designs, already cut, still say "Buy"); his card and the foot of his stock say whether today's order is still free.
- **Giving back pieces on approval (2026-12-27):** a piece taken on approval has "Give it back" under its card in his stock and in its detail in your box; it leaves your box and returns to his stock, its own head with it. Owned pieces stay yours.
- **Counter quotes in full (2026-12-27):** the three-line cap on a customer's words at the counter is gone; checked with the three longest quotes at 1280×720, 1440×900 and 1920×1080, no scrolling.
- **Cuts wear out (2026-12-27):** ECONOMY.wear { wearing:6, worn:8, cut:0.04 }, counted from the ledger since the piece was last renewed (G.recut). A worn piece is drawn through the th-worn filter on the forme and proof, and shows in the tally ("Worn cuts"), the delivery report and the Box (its Wear line, a "worn" mark on its card). Borders don't wear.
- **Combos to discover (2026-12-27):** ECONOMY.judge.secret, ten combos of tags (a tag twice = two pieces). Matched on any sheet, after the known combos (witchery, a menagerie); their pieces are never "out of place". G.found holds those printed; the Box's third page, the Commonplace Book, lists them, with a riddle on each blank page.
- **Pieces are never cut at your bench (2026-12-27):** the designer found it superfluous. Pieces are ordered from Hans Brandt (one a day) or taken on approval; the bench cuts emblem blocks only, and recuts worn blocks.
- **The alchemist is Doctor Tycho Vulcanus (2026-12-27):** the designer chose the name and the portrait. The face is a line engraving of Ramon Lull (Wellcome V0003713: long beard, fur hat), used only for the face. The old Khunrath scan is kept as assets/sources/portraits/kral-khunrath-retired.jpg. His id stays `kral`.
- **The delivered sheet is printed for real (2026-12-27):** the designer chose the mock-up "A in two colours": a realistic print, lightly cross-hatched and dithered, in the week's ink and paper only, no shadow. printSheet() (after showResult) hand-sets the type (each letter a hair off its line, the shop's damaged e, R, a and t, more of them each week), lays a canvas of the paper's dots over the sheet (a real leaf by the week's `stock`: fine = Philaster 1634, coarse = A Necessary Warning 1643, from PAPERLOOK in the content file; with folds, point holes, the seam between the two pulls and now and then Galton's thumbprint), and puts the sheet through #th-print: what is ink, swollen or slurred by the run, broken where the ink did not reach the grain (thin strokes spared), redrawn in exactly two colours. PRINT_RUNS sets each kind of run (good, pale, blotted, the frisket mishap, botched); a blotted run swells and slurs only in patches (#pr-blot), worst towards one edge, in two stages: a slight thickening over a wide patch, and a heavy core where counters fill, the swelling varies along each stroke, edges go fuzzy and specks of ink are thrown on the paper; the stages split against blotchy, letter-sized noise (the designer found an even blot too dark, then a stippled edge too digital, then a clean swelling too like a bold typeface). The paper was put back nearer the chosen mock-up (stains with lifted contrast, fine 0.34, coarse 0.42) when the designer found too little of the paper look; the sheet prints in the colours on screen (held over on a Saturday night), not the calendar week's; worn cuts crack along the grain and show wormholes. Each copy is seeded by the job. The sheet comes up off the press from its top edge (not with reduced motion). Test: tools/tests/printed-sheet.js.
- **The stipple stays, the frisket slip goes (2026-12-27):** the designer tried the delivered sheet as smooth paper without the stipple and cross-hatching, and asked for the stipple back: "it looks better". The slipped-frisket mishap (a run losing its right edge, 10 in the hundred docked) is retired, and no run loses its edge to the frisket; the iron screw now only keeps the press from splitting. The sheet's border is printed into the paper image at its edges, not drawn by the browser: one browser painted the CSS border a few in the hundred small inside the print filter (printed-sheet checks all four edges in the paper itself).
- **Early-week balance (2026-12-27):** worked over every week-1 job, an honest player printing plain texts with the starting box made about 2½d a sheet after paper and ink, about the rent by Saturday and no more; two jobs in three asked for something the box lacks (pay ×0.7 each), and a piece from Hans Brandt (4s–10s) cost two or three sheets' profit, so only sensations paid. Now ECONOMY.early { weeks:1, covered:3 }: in week 1 a job your box can already show comes three times as often (about 3½d a sheet, some 14s over the rent); and ECONOMY.brandtFirstOrder 0.5: his first order (a piece or a block, not a recut or his own Saturday design) is half price, and its button says so. Test: tools/tests/early-week.js.
- **Desktop only, for now (2026-12-27):** the designer turned the mobile version off. The one-screen 1440×900 stage applies at every size (DESK is matchMedia('all'), the desktop media queries are `all`), the phone layout's media queries are retired as `not all` with their old widths in a comment (nothing deleted), and the viewport is 1440 wide, so a phone shows the whole desktop stage scaled down. Test: tools/tests/desktop-only.js.
- **The game moves to Godot; the workshop first (2026-12-27):** today's web game stays as it is. The Godot game (godot/) starts with the real printing process in 3D, after Moxon; the jobs, people, cuts and texts come into it later.
- **The printer's dreams (2026-12-27, not built yet):** the designer's idea. Each night the printer dreams a scene that comes from the jobs printed that day. Some dreams are played, some are watched. The first is a horror chase: the Devil at Islington, as tall as a steeple, and you run. Every dream is built from the actual historical woodcuts used on the sheets, so no pictures need composing for it. Order of work: the workshop first, then the Devil dream.
- **The workshop stays in two colours (2026-12-28):** the designer saw the 3D workshop in ink and paper, with a brown tone block, and washed by hand in watercolour, and kept ink and paper. Things are told apart by how they are cut, not by colour. Visuals come next, before the Devil dream: the press first, then the things held in the hand, light and weather, and the sheet.
- **The look is an Abraham Bosse engraving (2026-12-28):** the designer's reference is Bosse's shepherd ("Voicy venir Philis", le Blond), as close as possible: fine, regular copperplate lines that swell with the shade and follow the form, lozenge cross-hatching in the shadows, thin outlines, much bare paper. This replaces the coarse knife-cut woodcut look for the 3D workshop. The printed sheets and the dreams keep their real woodcuts.
- **How the lines are made (2026-12-28):** they must look like ink printed on paper from a metal plate cut by an engraver's tool. Finest crossed lines, steadier hand, no thick outlines (the shading finds the edge). Rules in trials/bosse-lines/RULEBOOK.md and plate 4 of Bosse's manual of 1645: a groove enters and leaves as a point, deeper cuts are wider and blacker, ink creeps along the fibres, the wiped plate leaves a faint film. Only the visuals are worked on for now; missing printing steps, the second job and the Devil dream wait.
- **Free movement, one style (2026-12-28):** the engraved look must hold up when the player can move the camera freely, so nothing may depend on fixed views. The whole game keeps the engraving style, dreams included, unless the designer decides otherwise. Wanted next: more kinds of mark (flicks, dots between lines, scribbled cracks, knots) and rounder, worn shapes; and making it look still more like real ink on real paper.
- **Ink and paper (2026-12-28, on trial):** paper woven from the margins of two of Bosse's own prints; warmer, darker ink (#2c251d); plate tone near close cutting; uneven wiping; raised ink. The paper stays still on the screen, everything about the ink travels with the thing drawn. In the line trial only, not in the game yet.
- **Shapes and shadows (2026-12-28, on trial):** press after Moxon's plate of the old-fashioned press, turned and worn; ink table is a guess of the period, since Moxon has only a shelf on the press. Each material has its own way of cutting (`Wood.CUT`). Shadows run out unevenly, with more greys; cracks, knots, flicks and dots added. Speed on a real graphics card still to be judged by the designer. In the line trial only, not in the game yet.
- **Calm lines (2026-12-28):** the designer found the version with extra marks and more greys worse than the one before. Compared at screen size: the flicks, dots, cracks, knots and broken lines read as dirt, and the shadows had gone pale. Taken out; the new press and table stay. Lesson: judge at the size the player sees, not on big stills, and add marks one at a time.
- **Finer lines and the weeks' colours in the trial (2026-12-28):** the designer wants finer lines for their beauty. The least spacing went from 2.9 to 2.0 real pixels (in practice lines stand about 2.4 to 4 apart); measured in motion, no worse than before. The six weeks' ink and paper from the web game can be chosen in the trial.
- **Shimmer (2026-12-28):** the designer saw slight shimmering with the finest lines. Cause: the soft edge of a line was 1.24 pixels wide, so upright and level lines changed weight as they stepped between pixels. A tent exactly one pixel to each side keeps the ink constant; twinkle in the test scene fell from 0.032 to 0.010 (99th percentile, tests/twinkle.py). Rims are smoothed with 4x multisampling.
- **Moire on the walls (2026-12-28):** reported by the designer. On an enlarged Windows screen (125 or 150 in the hundred) the browser squeezed Godot's picture by up to a dot; `web/index.html` now sizes the canvas to exactly one dot for one dot. Wider lines on the walls were tried and gave no less banding, so they stay fine. Awaiting the designer's eye.
- **Moire, second round (2026-12-28):** still there on the designer's screen after the dot-for-dot fix, and not visible on this machine. The trial has buttons for the known cures, for the designer to judge: A softer edges, B unevenly placed lines, C wider lines on the plaster only, and all together.
- **The moire settled (2026-12-28):** the designer chose "All" with "Finer": softer edges, lines placed a little unevenly, wider lines on the plaster, and spacing 1.6. This is now the trial's standard. The workshop game keeps its old look until the designer says to move it over.
- **The engraved look goes into the workshop (2026-12-28):** the designer asked for it. `godot/` now has the chosen lines, warm ink on real paper, and the joiner's press and ink table. How it plays is unchanged.
- **One ink, one paper (2026-12-28):** the bars, cards, buttons and the sheet held up to be read now use the room's warm ink (#2c251d) and its own paper (#ece2d0, with the same real fibres). `tests/colours.tscn` holds them together.
- **The crew's review, paused (2026-12-28):** eleven reviewers were asked to look at the workshop and report only. Four finished: UX, master printer, movement, sound (`docs/crew/`). Stopped before finishing, to save the designer's credits: cameraman, artist, first-time player, 3D models, lighting, speed, replay; anything in `docs/crew/unfinished/` is unchecked. The designer has approved the new sounds (heard: the pull, well-inked balls); they are not in the game yet and should go in together with a firm stop at the end of the pull. Nothing else from the reports is decided.
- **Three orders a day (2026-12-28):** replaces the plan for a hand-played printing game of nine stages. The designer: "instead of making a whole new interactive mini game, what we'll do is merge with what we have". The Godot game is now a small loop, all in the 3D workshop: three orders each morning, take one; choose its text, one of three arrangements and a border while the sheet changes in front of you; cut the block with five numbered marks in order, on a real block on the bench; then Ink, Pull and Hang up, one button each, which play by themselves and can be skipped. The customer says a line about the text and the print, the sheet joins the drying line, and the next morning brings three more. No money, heat or story yet: "we can add the rest later if needs be".
- **No more building your own picture (2026-12-28):** in the Godot game the figure pieces and scenes are gone; every order wants one whole block. Starts with the 32 orders that already did (29 blocks). The other 129 are to be matched to whole period woodcuts already collected, the matches shown to the designer first; those without a good match are set aside, never deleted. The web game keeps its composing and is left as it is.
- **The luck of the print (2026-12-28):** pure luck, whatever the player does: 80 clean, 17 pale and 3 spoiled in a hundred, as the journeyman's odds were. A spoiled sheet is flooded, slipped or barely printed at the foot. A block once cut stays on the shelf and is not cut again.
- **The nine hand-played stages are retired (2026-12-28):** kept working in `godot/main.tscn` and `scripts/main.gd`, whose press and camera the new day uses. The approved new sounds are in, with a hard stop at the end of the pull and the bar thrown back fast.
- **After the designer's first play (2026-12-28):** 32 orders are enough for now; the other 129 are not to be matched yet. Wanted later: the intro, and a first job that teaches. Customers now knock at the shop's half-door one at a time and say what they want; each can be taken or asked to wait, and those turned away say so when the day's work is chosen. The cut block stands up in relief, like the web game's (hatched faces on dark sides, `data/pictures.py` works out the heights). The mallet strikes slower: two taps to bed the block, two blows to each wedge.
- **The card over the button (2026-12-28):** "What the sheet says" could grow to 2,300 pixels on a pale or spoiled sheet, because a wrapped label without a width asks for one line a word. `tests/day.tscn -- <folder> soak <0-3>` plays all 32 orders and fails if anything ever lies over the buttons.
- **The first job is a lesson (2026-12-28):** asked for by the designer. The game opens with "Show me the work" or "I know the work". In the lesson only Tobias Ward knocks (the lovers ballad), and the apprentice says what to do in the bottom bar, one step at a time; the choices of the page appear one after another. The lesson's print is always clean, and the apprentice then gives the true odds. Test: `tests/day.tscn -- <folder> lesson`. The intro is still to come.
- **No customers at the door, no full rebuild for now (2026-12-28):** the designer tried the half-door and took it out: each morning there are three order cards to choose from, as before ("Other orders" puts one back). The door is kept in `docs/retired/`. Moving the whole web game over (money, town, stories, six weeks) was considered and put off.
- **Shop by day, dream by night (2026-12-28):** the designer's direction: elaborate dreams at night made of what you printed, the shop by day. Suggested and not yet decided: keep the tiers of words, the witchfinder and alchemist stories, print quality, weekly colours, a simple purse with rent, one measure of the town's talk; drop picture building, Brandt, supplies, moneylender, gear, books, the secret press, helpers and reprints; one or two weeks long.
- **One day and its night, first version (2026-12-28):** printing the witchfinder's Devil sheet brings the Devil's dream (`godot/scripts/dream.gd`). A lane at night in the engraved style, hung with your own sheet; every creature is a piece of that sheet's woodcut (`data/dream_cuts.py`), standing as a flat figure. The words decide it: plain, he only watches; sensational, he walks after you; inflammatory, he runs. A pale or spoiled sheet makes worn figures. Being caught costs nothing yet. Other sheets bring no dream so far, and the start screen says so. The Devil sheet is one of the three orders until it is taken. `#dream` at the end of the address goes straight there.
- **The finished sheet is held up as tall as the screen (2026-12-28):** asked for by the designer; the bars give up their words while it is read.

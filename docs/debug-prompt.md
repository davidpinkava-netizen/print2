Do a full bug and consistency check of Type High (prototype2.html on branch claude/trusting-darwin-hgo8cb). Go through the whole game as a player would, notice every mistake, fix what's clearly wrong, and report the rest to me.

HOW TO WORK
1. Serve the repo locally and drive the game in Playwright with ?debug. Use the debug hooks (window.__typeHigh, __fm, __fmCheck, __gl, TYPE_HIGH.BOOKS/BLOCKS). Collect page errors and console errors on every page.
2. If the scratchpad test scripts are gone (t5, pt6, ui/five, side2, float, smooth, swap, head, flat2, drop, cutproof, heads2, recall, blk, glchk, glass2, glass3, press, stress, mix, play), rebuild what you need. Run node tools/check-content.js first.
3. Look at the screens, not only the numbers. Take screenshots of each screen and read them. Something a test passes can still look wrong.
4. Work through the checklist below, and in every area also compare (section G) and look for the visual mistakes in section H: like with like, promise with result, before with after. For each problem, note where it is, how to make it happen, and what you expected.
5. Sort every finding with DECIDING WHAT TO FIX below: fix, ask, or leave.
6. After fixing, rerun everything. Then build the index, commit, push, and update the artifact (index.html only, because of the 512-file limit).

LOOK FOR WHAT NOBODY HAS LISTED
The checklist below is a starting point, not the limit. Assume the game has mistakes nobody has thought of yet, and go looking for them:
- Before the checklist, play for a while with fresh eyes and no list at all, and write down everything that strikes you as odd, ugly, confusing, unfair, slow or out of period.
- Play as different players: a careful one, a careless one who clicks fast and out of order, a greedy one chasing money and sensation, a timid one who refuses everything, and one who tries to break things.
- Look at what changed recently (git log and the diffs since the last check) and test those parts hardest, including how they affect older parts of the game.
- When you find one mistake, look for the same kind of mistake everywhere else.
- Anything wrong counts, even if it isn't on the checklist. Add new kinds of check to this file when you find them, so the next run looks for them too.

NEW OR KNOWN
Keep docs/debug-log.md: a dated list of every problem found, what was done about it, and anything left open. At the start, read it. At the end, add this run's findings to it. In the report, mark every finding as new, came back (was fixed before), or still open from last time.

DECIDING WHAT TO FIX
Read docs/decisions.md first: it holds my rulings. Never go against one, and never ask again about something it already settles.

Every finding goes in one of three piles.

1. FIX IT (no need to ask). All of these must be true:
- The game is plainly wrong by its own standards: it crashes or gets stuck, does something different from what it says, contradicts itself (a number, a sentence and a picture that disagree), breaks a rule in docs/decisions.md, or one element differs from all its siblings that share a settled pattern.
- The right answer is obvious: there is only one sensible fix, and it brings the thing back in line with the rest of the game rather than inventing anything new.
- The fix is small and local, doesn't change how the game plays or feels, and can be checked with a test or a screenshot.
Examples: an error, text cut off, a leftover panel, "15S" for shillings, a disabled button that looks pressable, text under 13px, a picture turned negative, a typo, a label that doesn't match the number beside it.

2. ASK ME FIRST. Any one of these is enough:
- It changes how the game plays: money, prices, pay, chances, days, what jobs ask for, what a character does.
- It changes the story, a character's words (beyond a typo), a picture, a portrait, a font, a colour or the layout of a screen.
- It removes or adds content, a feature or a screen.
- There are two settled patterns in conflict and I need to say which is right.
- It's a period-accuracy question where sources could go either way.
- The fix is big, touches many parts of the game, or would take more than about an hour.
- You'd describe the fix as "I think it would look better if…".
Put these together in one list at the end, each with: what's wrong, a screenshot (before, and a mock-up of the fix if it's visual), your suggestion, and the other option. Don't stop the check to ask one at a time.

3. LEAVE IT (log it only):
- Taste with no rule behind it, where the game is consistent with itself.
- Deliberate roughness: the woodcut crudeness, uneven inking, old spellings, scan texture. These are the look, not mistakes.
- Anything already parked or declined in docs/decisions.md.
- A harmless corner case no real player would hit, with no wrong result.

When unsure between piles, choose the more careful one: ask rather than fix, log rather than ask.

Order of importance, for the report and for which to do first:
1. Breaks the game: crash, stuck, lost save, wrong money, an ending that can't be reached or comes wrongly.
2. Misleads the player: says one thing, does another.
3. Breaks a rule in docs/decisions.md.
4. Inconsistent with the rest of the game.
5. Looks off, but is consistent and harmless.

After each fix: rerun the tests and compare before and after screenshots, so the fix changed only what it should. If a fix turns out bigger than expected, undo it and move it to the ask pile.
When I answer the ask pile, add each ruling to docs/decisions.md, so the next check knows.

CHECKLIST

A. Full playthroughs
- Play the whole six-week season at least twice with different random seeds: once mostly printing yourself, once leaning on the apprentice (and the journeyman once you have him). Accept, refuse and let offers lapse.
- Get every kind of job onto the board at least once: figure jobs, woodcut jobs, scene jobs, books, and the witch-finder jobs.
- Reach every ending: arrest, debt, and surviving the season. Check each ending screen.
- Make sure every pop-up and story event can actually fire (Crouch's offers, the curse, Silas Sparrow's protection, warrants, Pell's new ink and paper, Nathaniel Sly, the stranger from Prague and so on), that each fires only when it should, and that none repeats when it shouldn't.

B. Rules and numbers
- Money: purse, rent, debt to Mother Gilby, the debt limit, the weekly report breakdown. Does every penny in and out add up?
- Paper and ink: the standing order, buying from Pell, running short mid-job.
- Pay: the tally on each job matches what is actually paid (accuracy, sensation, extra sales, seen before, late pay, apprentice and journeyman cuts).
- Reputation, heat and arrest: bad comes easier than good, and the warrants and protection work as described.
- Days: one print a day per person, big pictures keep the printer busy, books take several nights, nothing runs past the last day.
- Owning pieces: cut at the bench, buy from Hans Brandt, boxwood never runs out, and owned pieces stay owned.
- Saving: save at night, reload, Continue and New game. Nothing is lost or doubled, including halfway through a book.

C. The board (forme) and the looking glass
- Every job opens on the board. Pieces lift, swap, float away and sink without jumps, flicker or a scrollbar flashing.
- Unowned pieces and borders are flat solid black on the board and use the dot tint elsewhere. Nothing darkens the board, and no type hovers.
- The Proof tab, the corner proof and the large proof all match the sheet as it will print.
- The glass follows the pointer, zooms with the wheel (1.5 to 4) without scrolling the page, lets clicks through, turns off with Escape, and disappears whenever the board isn't on screen.
- Resize the window while things move. Try 1024, 1280, 1920 and 2560 wide, short screens, 740 wide (no board) and a phone width.

D. Design rules (report every break)
- Two colours only, ink and paper, in all six weeks' colour pairs. Check pop-ups, dialogs, the press room and endings too.
- Pictures and designs in the Saturday-night windows (ink and paper swapped): they must still print as ink on paper, never turned negative or showing stray paper-coloured patches. Zoom in on every picture in every dark window.
- Fonts: blackletter only for the masthead and ballads. Roman for text, italic only for speech and titles, small caps for labels, bold only for figures.
- Nothing smaller than about 13px except the footer.
- No frames round the sheet, pop-ups, windows or the job screen, and no printer's flowers.
- Menus change instantly, with no fades. No text fades on the main page.
- Every line on the printed sheet comes from a source image.
- Customer portraits are unchanged, customer tags are short, the main emblem is 170px.
- Pop-up pictures are cheap broadside-ballad cuts, one per pop-up.

E. Words and history
- Read every piece of text the player can see: spelling, grammar, repeats, text cut off or overflowing, wrong names, his/her mix-ups, numbers in words that disagree with the figures.
- Everything fits 1640s London: money, prices, trades, laws and language. Witches are hanged, not burned. Familiars are traditional. No modern words or ideas.
- The same thing should be called the same name everywhere (woodcut or block, the box of designs, etc.).

F. Odd cases
- Keyboard only: Tab, Enter, Space, Escape on every screen. Focus is always visible and never lost.
- Reduced motion. Clicking twice quickly. Pressing back mid-animation. Starting a print while the board is still building.
- No money, no paper, the apprentice busy, everything owned, nothing owned, the last day of the season.
- The playtest panel (?playtest): jumps, setting state, firing events, bug notes.

G. Notice and compare
Don't only check each thing on its own. Put things side by side and look for differences that shouldn't be there.
- The same kind of thing everywhere: every button, label, tab, side panel, pop-up, dialog and card should look and behave like the others of its kind (size, spacing, font, wording, where it sits, what happens on click). Compare figure, woodcut, scene and book job screens with each other, and the counter, bench, press room, night and ending screens too. List every element that differs from its siblings.
- Promise against result: what the job screen says (the tally, "Your own hand: …", the proof) against what actually happens after printing (the sheet delivered, money paid, heat and reputation changes, the night's news). The proof should match the printed sheet exactly.
- Words against figures: every sentence that quotes a number, price, day or count should agree with the real value in the game state.
- Before against after: keep screenshots of each screen from the live artifact before you change anything, take them again after your fixes, and compare them pixel by pixel. Every difference should be one you meant.
- Week against week: the same screen in all six weeks' colours should differ only in colour.
- Size against size: the same screen at different window sizes should keep the same parts in the same order, with nothing missing, overlapping or cut off.
- Game against design: read DESIGN.md, DESIGN-printshop.md, DESIGN-rethink.md and RESEARCH-printshop.md, and list anything the game does differently from what they describe (and say which seems right).
- Run against run: the same seed played twice should give the same game; different seeds should still feel fair (no job that can never be done, no run that always ends in debt or arrest).
- Repeats: pop-ups, pictures, customer lines and texts that turn up too often, or two different things that look or read almost the same.

H. Visual mistakes: does it make sense?
On every screen, at every step, ask: would a player understand what they are looking at, does it look like it belongs in a 1640s print shop, and does it look like the rest of the game? Anything that doesn't make sense is a finding, even if it isn't listed here. These are the kinds of mistake this game has had, or could easily have:

Colour and tone
- A third colour: grey halos, coloured edges, a browser-default blue or black, a scan that kept its brown paper tone.
- Pictures that don't take the week's colours (missing the duotone), or take them the wrong way round.
- Swapped colours gone wrong in the dark Saturday-night windows: negatives, paper-coloured patches, pictures with a box of the wrong colour behind them.
- Poor contrast in some weeks (red on khaki, blue on grey): small text, dashed lines, the dot tint or selected states that can barely be seen.
- Shadows, lifts and highlights that aren't the ink colour at a strength, or that darken the board.
- The ghost dot tint and the flat black for unowned pieces used in the wrong place (dots on the board, black off it), or a mix of both on one piece.

Pictures and cuts
- Leftover bits of the source scan: library stamps, page numbers, shelf marks, ruled edges, neighbouring letters, dirt, a cut-off corner of the next picture.
- Halos or a white box round a cut-out, jagged or eaten edges, holes where the paper showed through.
- A picture stretched or squashed, cropped through a head or a hand, upside down or mirrored by mistake (or not mirrored on the forme where type must read backwards).
- A picture that doesn't match its caption, its character (wrong sex or age), or the job (a burning where it should be a hanging, a figure cut in half, a familiar that isn't a traditional one).
- Something out of period in a picture: clothes, objects, buildings, lettering.
- The same picture twice on one screen, or the same picture for two different things.
- Pop-up pictures that aren't cheap broadside-ballad cuts, or two pictures in one pop-up.
- Blurry pixel art on the board, or crisp art where it should be rough; moiré in hatching or the dot tint at some sizes or screen densities.
- Lines on the printed sheet that were drawn by code instead of coming from a source image.
- Broken pictures: an empty box, a missing image, a picture that pops in late.

Type and words on screen
- Wrong font for the job: blackletter outside the masthead and ballads, italic on something that isn't speech or a title, bold on something that isn't a figure, small caps on running text.
- Text under about 13px (except the footer).
- Small caps or capitals turning things wrong: "15S" for shillings, "£1 4S", names in shouting capitals.
- A character the period fonts don't have (✓ → × · — “ ” ſ), falling back to a modern-looking font.
- Text cut off, overflowing its box, overlapping a picture, wrapping awkwardly ("START IT / YOURSELF (3 / DAYS)"), a single word alone on a line.
- Mixed capitalisation of buttons and labels, straight and curly quotes mixed, inconsistent names for the same thing.
- On the printed sheets: long s used at the end of a word, period spellings that change between sheets, a title too big for its box, a drop cap that doesn't match its paragraph, gaps or rivers in justified text, the date or the printer's name wrong.

Layout
- Frames round the sheet, pop-ups, windows or the job screen; printer's flowers anywhere.
- Things that jump: a layout that shifts when fonts or pictures load, a dialog that changes size between two pages of the same pop-up, the page scrolling by itself.
- A scrollbar that flashes, a page that scrolls when it shouldn't, something sticking out past the edge of the screen.
- Overlaps: sticky bars covering content, the print buttons over the sheet, the looking glass over the counter, a pop-up behind another.
- Columns that are mostly empty on one kind of job and full on another; things in a different place or order on similar screens.
- Something that only looks right at one window size.

States and feedback
- A button that looks pressable when it isn't, or the other way round (outline when disabled, none when enabled).
- Selected, bought, owned, missing and new: each should look the same everywhere, and the player should always be able to tell which is which.
- A hover-only clue (keyboard and touch players never see it), focus that can't be seen, a cursor that suggests the wrong thing.
- An action with no visible result, or a result shown before or long after the action.
- Old things left on screen: a panel from the last job, a lens or a lifted piece that should have gone, a stale number.

Motion
- Fades or slides on menus and screens (they must be instant); abrupt jumps on the board (it must be smooth).
- A piece or part moving that shouldn't (the whole body when only the head changes), moving the wrong way, flickering, or caught half-way in a screenshot.
- Anything that moves out of its frame for a moment and back.

Making sense
- A number, picture and sentence that disagree with each other on the same screen.
- A label that promises something the game never does ("Not yet", "Next week, gone").
- A screen that leaves the player not knowing what to do next, or why a button is greyed out.
- Anything that would look wrong to someone who knows 17th-century printing.

REPORT
Give me one list sorted by how much it matters:
Mark each item as new, came back, or still open.
1. Fixed: what was wrong and what you changed.
2. Needs my decision: the problem and your suggestion.
3. Checked and fine: one line per area.
Use plain words, as for someone who doesn't read code. End with one short question.

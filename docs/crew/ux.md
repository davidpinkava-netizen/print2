# UI and UX: is it fun?

**Keep:** the pull, beating the type, and the sheet held up as the verdict.
**Trouble:** they are three of nine equal steps. About 25 s of a full play, and 11 s of every sheet, is waiting.
**Verdict:** a lovely demonstration, not yet a game. Make inking, pulling and the run the game.

## Stage by stage
Seconds are estimates; nobody was timed.

| Stage | 1st / 10th time | Decision, skill | Reward, fun | Do |
|---|---|---|---|---|
| Set | 25 / 7 | find letters | your word in print; yes | **keep** |
| Lock up | 30 / 14 | none: 12 equal clicks | ring; briefly | **shorten**: 4 knocks; automatic later |
| Wet | 14 / 7 | speed | drips; once | **first time only** |
| Ink | 35 / 9 | how much, where | yes, once fair (1) | **keep** |
| Lay | 15 / 7 | aim | low | **merge** into the fold |
| Pull | 45 / 9 | when to let go | best in the game | **keep** |
| Read | 20 / 8 | none | the verdict; yes | **shorten** |
| Wash | 17 / 9 | none | mild | **automatic** |
| Put back | 20 / 9 | same as Set | a chore | **automatic** |

Now: about 3½ to 4 minutes, then 80 s. A further sheet: 30 s and five button clicks.

## Recommended flow
**First play, about 2½ minutes:** Set 20, Lock 8, Wet 8, Ink 25, Lay 5, Pull 40, Read 12, the run 30, clearing away 6 (watched, skippable).
**Later, about 60 s:** Set 6, page locked and paper damp already 3, Ink 7, first sheet 12, Read 4, the run 25, clearing 3.

**The run.** After the first sheet: "Print the run". Five turns of 5 s, each standing for fifty sheets (and saying so). The apprentice inks and lays; the carriage rolls itself. You only pull, let go at the knock, pull, let go. One decision: his balls run dry and sheets grow paler until you click the ink table; too often, and they clog. A bad pull spoils its fifty but never stops the rhythm. End: "250 printed, 200 clean."

## Findings
1. **must, small. Inking punishes care.** One exact pass (20 dabs) is clean; a second pass prints "Black and filled in nearly everywhere". Measured in the game. In my model of careful but uneven players, 16 in 60 were ever clean. *Do:* let each dab bring the type half way towards a level set by the balls (ball ink × 1.6), instead of adding for ever (`main.gd:578`). In the model they are then clean from 20 dabs on. Let ball ink reach 1.3, so that overloading should still flood it.
2. **must, small. Inking never says "enough".** `say_ink` (509) speaks of the balls, not the page, and "Lay the paper" is lit from the start. *Do:* say "The foot is still pale", then "Even all over. Lay the paper", and light the button only then.
3. **must, large. Repeating is a chore.** *Do:* the run, above. The web game's rule is "one pull stands for the whole run": the designer must choose. Cheapest: one good sheet prints the run.
4. **must, middling. Nine steps look and feel like a work list.** *Do:* automatic Wash and Put back. Lay is one click: the paper lands square and the frames fall. Bar: Set, Print, Clear away.
5. **should, small. The wait after the pull.** Lifting takes 5 s. *Do:* once, then 1.5 s; a click hurries it.
6. **should, small. The crank is long.** 2.7 turns a sheet. The wheel needs about 100 notches; A and D 100 presses, since holding does nothing (234). *Do:* 5 cm a notch, holding works, the carriage catches at each mark (a 2 cm miss already prints clean), and runs out by itself after the second pull.
7. **should, middling. The verdict does not point.** Up to eight faults in fixed order; praise only if all is perfect. *Do:* one thing done well ("Good pull: sharp all over"), then the worst fault only, a pointing hand beside its place on the sheet, and the cure.
8. **should, middling. What can be grabbed is unclear.** Only the cursor tells; in Ink, Lay and Wash it is a hand over everything (226). *Do:* the thing stirs under the hand: the wedge rocks, the paper lifts.
9. **should, small. Clicks are lost.** Dropped during a knock and most of each camera move (242). *Do:* remember the last one.
10. **should, small. A wrong letter comes up unexplained** after bad sorting (316). *Do:* say "A W was lying in the V box". Goes if Put back goes.
11. **should, small. Words.** One line per stage:
   - "Lock up the forme" → "Tighten the page. Knock each wedge until it rings."
   - "Beat the forme" → "Ink the type. Dab the balls on the ink, rub them together, then dab the page all over."
   - Pull: "Turn the crank to the first mark." Then "Pull the bar. Let go when it knocks." Cut the long platen note to "Two pulls make a page."
   - "Black and filled in in the middle" → "Clogged with ink in the middle".
12. **could, small.** Nothing says that Esc pauses.

## Take out
"Throw it away" (decides nothing), "Shift it", and both "Wet" buttons unless the paper is wrong.

## Unsure, not checked
- Whether Set stays fun; the word is always NEWES.
- Fifty sheets a turn, and an apprentice at the balls: for the history reviewer.
- I did not play by hand or hear the sound.

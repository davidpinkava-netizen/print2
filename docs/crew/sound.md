# Sound: review
**Works, keep:** sounds are tied to real events; the wedge that rings when tight is the best idea here; three states of the pull (bite, knock, crack) exist.
**Verdict:** the timing is mostly right, the sounds are placeholders. The loudest moment of the game is nearly silent on a laptop, half the feedback cannot be told apart, and between actions there is dead silence.
**Nobody has listened to anything, old or new.** All judged by measurement and from the code.

Made: 46 files for the five most important sounds, before-and-after pieces to hear, and a plan for every action: `S/crew/sound/new`, `demo`, `PLAN.md`, `better_sounds.gd`.

## Findings
1. **must, small. The knock is lost.** It is one 56 Hz tone; 98 parts in 100 of it lie below 200 Hz, where laptop speakers give almost nothing. What is left is about as loud as a letter dropping, and 13 dB weaker than the wedge's ring (measured). The bite is nearly the same sound (59 Hz). Text says "it bites, then it knocks", but the ear cannot tell. Use `press_bite`, `press_knock`.
2. **must, small. The squeeze is a pile, not a groan.** main.gd:700 starts a new half-second creak at every thirtieth of the pull: 8 in 0.43 s, and 9 sounds are running when the knock comes (logged). The knock stands 2 dB above them on a small speaker; with one groan that follows the hand it stands 12. Loop `press_groan_loop`: loudness from `force()`, silent when the bar stops, cut to nothing in 0.05 s at the knock.
3. **must, small. Ink cannot be heard to be right.** The sticky sound (main.gd:553) only grows a little with the amount of ink, says nothing about evenness (`mixed`), is well under the pat, and comes at 0.24 s when the ball leaves the type at 0.12. Use three lifts: under 0.12 `ball_ink` `dry`, under 0.7 `mixed` `lumps`, else `even`, all at 0.12 s.
4. **should, small. Every take is the same.** Each sound is made once with a fixed seed. The four wedges sound exactly alike; so do all five letters put back. Play one of 3 or 4 takes, never the last one again, pitch 3 in the hundred either way.
5. **should, small. The mute is hidden.** Sound on/off exists, but only behind Escape, and no text or button says so. It is forgotten at the next visit, and there is no volume. Add a small word "Menu" at the right of the top bar; in it two sliders, "Work" and "Street"; remember them.
6. **should, middling. The room is dead.** No bed at all. A low street through the leaded window: cart, voices without words, sparrows, a far bell, 30 dB under the knock. No fire (there is no hearth) and no second press (nobody is there).
7. **should, small. Too tight sounds like better.** Knocks 5 and 6 only ring higher, so the mistake sounds like a reward. In `wedge_5` and `6` the ring chokes and wood groans. Easing a wedge (right button) now sounds like a knock; make it quieter, with a slip.
8. **should, middling. The carriage patters.** At a brisk turn, wood knocks 20 times a second, up to 8 at once, and hides the click of the black mark, the one thing the player waits for (main.gd:676). One rolling loop that follows the speed, and dips as the mark clicks.
9. **should, small. Wrong moments.** The frisket's clack comes as it starts to open, 0.7 s early (main.gd:778). Rubbing the balls makes noise with the hand still (534). Water repeats by the clock, not by the brush (918).
10. **should, small. Silent but should not be:** drawing the dripping paper out, throwing a sheet away, lifting the forme's corner, the bar leaving its catch.
11. **could, small. Letters.** Stick and box use one tick at two pitches. `letter_stick` is one hard click; `letter_box` tumbles among the others.
12. **could, middling. Real recordings** for paper, brush, water and street. A CC0 collection is on archive.org (names in PLAN.md).

**Checked, fine.** No clicks at the ends of sounds, nothing over the top. 16 can play at once; the most I logged was 10 (a 17th would be dropped without notice). No sound is asked for before the first click, so the browser's rule does no harm today; a street bed must start on the first click, not at loading. The web build does start sounds after a click (seen in Chromium).

## Take out
- The `bell`: made at every start, never played. No victory bell in its place.
- The eight creaks; the timed water.
- Music: it would cover the sounds that teach.

## Unsure
- Everything about beauty. Listen first to `demo/pull_now` and `pull_new`, `beat_now` and `beat_new_even`. Made wood may sound like plastic; if so, use recorded creaks and mallets.
- That well-inked balls hiss is modern printers' lore about rollers, from memory; I found no 1647 or Moxon source.
- The new files are not wired into the game, nor tried in a browser. Changing a loop's loudness while it plays there needs a test.
- My browser never blocked sound, so I could not watch the rule at work. Firefox and Safari not checked.
- The recordings: licence read, sound not fetched; the download computers are closed to this session.

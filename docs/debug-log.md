# Debug log

Every problem found in a full check, newest first. Read this before a check, add to it after.

## 2026-12-26: Hans Brandt's Saturday visit (fixed 2026-12-27, except the fleuron question)

Fixed:
- In his dark Saturday-night window the designs were wrong: cut designs showed paper-coloured patches and drawn designs came out as negatives. They now sit on paper cards, ink on paper, as they print.

Still open:

- The title says "Exclusive Designs" but usually only one of the three is his own exclusive.
- A border that is exclusive doesn't say so (the border details stop before the "Exclusive" line).
- "Next week, gone" is untrue: his exclusives stay in his bag until bought.
- "They will sell a lot" / "Expensive new designs": some sell only 2 in the hundred more and cost 6s.
- Buy it / Put it back have no outline when they can be used, but a dashed one when they can't: the wrong way round.
- Small caps turn shillings into "15S" (also "Buy it · £1 4S" on woodcut jobs).
- Drawn pieces are thin and small in the dark window (the sickle, the devil).
- The "Saturday night" kicker on every pop-up and the price label are 11.5px; "6s from your purse" 11.8px; the "bought" tag 10.5px.
- "Customers ask for it: Not yet" on exclusives, but no job ever asks for an exclusive.
- In debt the button says "more than your purse", which reads oddly when the purse is below nothing.
- Saturday-night purchases are booked into the next week's books (the report is drawn up before he calls).
- Only 5 Saturdays with a visit and one exclusive each: at most 5 of his 15 exclusives can ever be seen.
- Question: "A German flower border" against the no-printer's-flowers rule; "A row of fleurons" too.

## 2026-12-26: final check of the board on every job

Fixed:
- The looking glass stayed on screen over the counter after "Start It Yourself" on a book.
- Six kinds of small text were 11–12px (small buttons, "The text — how far will you go?", Plain/Sensational labels, sensation numbers, the reason under print buttons, "On a sheet"). Now about 13px.
- The book's title-page proof was squashed in the left column, the corner and the large view.
- Starting a print while the board was still being drawn caused a hidden error (drawing at no size).
- Woodcut jobs had no "Asked for" line and no tally (accuracy, sensation, extra sales, what the job pays). Both added.

Still open:
- The labels at the top of the side panels are 12.5px.
- On narrow screens (no board), woodcut jobs still have no tally.
- A woodcut job only ever offers the block it asks for, so the stand-in wording in its tally never shows (by design).

## 2026-12-26 — full review, suggestions only (no game changes)

Report with screenshots and mock-ups: https://claude.ai/artifact/TM8JxeoZtx247LKxonNNhS

To fix (rule already written):
- F1 new — Honesty: "The same body served last week…" shows even when untrue (week 1); arrest ending says "Nothing you printed made anyone talk"; Monday counter shows "loss £1 4s" before any work; Brandt's "exclusive / next week gone / sell a lot" (still open, see above).
- F2 new — Modern glyphs from a fallback font: → ×18, ← ×1, ✓ ×6, × ×15, ‹ ›, ▸ ▾.
- F3 new — "sells +1%"; effect lines lowercase and with a hyphen for minus; sermon sheet opens with ” (straight quote turned the wrong way); "a Book (3 sheets)".
- F4 still open — text under 13px (meter labels 9.3px, offer tags 11.5px, Refuse/Accept 11.2px, side-panel labels 11.2px, "bought" 10.5px, tags 9px narrow). At 13px the meter labels collide.
- F5 new — counter: dangling "·" before ANSWER TODAY; pager hidden under the order book.
- F6 new — morning art: shut door picked whenever anyone gave up (6 of 12 mornings); "OXFORD" lettering on London mornings; one person gets three lines in one morning.
- F7 new — phone: emblem fills the first screen, bottom bar covers the first offer; job chips run off the edge.
- F8 new — season ending has no picture.
- F9 new — "Week 2 of 6" vs "week 2"; narrow block job has no tally; Joiner card heading wraps to 3 lines.

To decide: money inside small caps (15S); his/her for characters instead of "their"; signature A/A2 and catchword on intro; week-one bankruptcy; Brandt's fleuron border; the retired ?press room.

## 2026-12-27 — the F list and the Brandt items fixed

Test: `tools/tests/review-fixes.js` (21 checks). Full scratch suite, stress and play runs clean.

Fixed:
- "The same body served…" only when that body really printed for another customer, and says when (this very morning, earlier this week, last week…).
- The arrest ending says why (the cellar, or the talk) instead of "Nothing you printed made anyone talk".
- Before any takings the week line reads "Takings nothing so far · rent £1 4s due Saturday", not a loss.
- No more → ← ✓ or disclosure triangles: words instead ("Turn the Page", "Asked for: the Devil: there", "1 of 1 asked for, all there", "Buy paper and ink…"). × and ‹ › are kept: IM Fell has them.
- "sells 1 in the hundred more" instead of "+1%"; effect lines start with a capital and use the minus sign; goodwill −2 with a minus; titles in pop-ups no longer capitalise small words ("A Sermon Preached in the Fields"); the sermon's quotation opens with “ ; "a book".
- Every CSS font size under 13px raised (91 rules; the footer stays small). The meter's middle label and ends drop to a second line so they don't collide.
- Counter: the stray "·" before ANSWER TODAY is gone and the tag sits at the right. The page arrows under the shop column were for the shop's cards (the Box of Designs was on page 2): "Joiner, Smith and Founder" now fits on two lines and the Box shows on page 1. (The review was wrong that offers were hidden.)
- Mornings: the shut door only when someone has gone, never two mornings running; the Oxford picture is out of the London round; one paragraph per person.
- Phones: the emblem is hidden, so the offers come first; customer traits read as a line, as on desktop.
- The season ending has a picture (the printer at his ledger).
- Narrow block jobs have the "Asked for" line and the tally; a stand-in now says "a stand-in" instead of claiming the block is there.
- Brandt: three designs of his own each Saturday (unseen ones first, so all 14 that can be offered come out); the title says what's in the bag; no "Next week, gone" or "sell a lot"; borders say Exclusive; "No job asks for it" instead of "Not yet"; buttons in his night window have a solid line when usable and dashed when not; money in small-caps labels is set in roman (11s, not 11S); "coin only, and your purse is empty" in debt; what you buy on Saturday night goes in that week's books (he now calls before the books are written up).

Still open / to decide: Brandt's fleuron and flower borders against the no-flowers rule; his/her for characters; the A/A2 signatures; week-one bankruptcy; the retired ?press room.

## 2026-12-27 (morning) — fresh debug pass
- FIXED (new, reported by the user): text ran off the stage. On the Delivered screen a long report pushed the button out of the frame; on the job screen the third text was cut off at the bottom, and clicking it scrolled the hidden column so the customer's quote vanished off the top. Now a no-scrolling fitter tightens text (never under 13px), the Delivered button sits under the report, a hidden scroll is put back, and pop-ups shrink their picture, then their text. Checked on all 124 jobs and 19 kinds of delivery.
- FIXED (user request): "Mr Thorne will be pleased / won't like it" moved into the text's banner; the chosen text's black banner shows its words in paper colour.
- FIXED (new): money in small capitals in two places (the purse line, the text prices). The Box tab counts were 10.8px.
- FIXED (new): week 1's books said "better than last week"; now "than when you opened".
- CHECKED, fine: every job's asks are covered by a piece you own or are shown; he/she lines; "pays when they are" means the sheets.
- OPEN (ask): in bot play-throughs every style went bankrupt: timid by day 12, careful (plain texts only) by day 12–18, greedy buying everything by day 6. The bots are crude, but a careful honest player losing by week 3 may be too hard. A balance question for the user.
- Bot notes: the persona bot (scratchpad persona.js) plays greedy, timid, careless and careful with the real buttons.
- DONE (user request): new pieces are found in Hans Brandt's stock instead of being slipped into the box with random extras on accepting a job. Tested by tools/tests/brandt-stock.js (186 job checks, none missing).

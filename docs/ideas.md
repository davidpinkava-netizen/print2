# Game ideas log

Ideas for Type High that aren't built yet. Each says what it is, why it would help, and where it stands.
When one is built, move it to the bottom under "Built" with the date, and add the ruling to docs/decisions.md.

Status words: **proposed** (not yet discussed), **liked** (the designer is keen), **parked** (kept, not now), **building**.

---

## The sheet-designing stage

At the moment designing a sheet is mostly a checklist: the tally shows the right answer, and adding pieces rarely costs anything. These ideas would give the picture real trade-offs.

### 1. The licence and the disguise — liked, with a worry that it may be too complicated
Gilbert Mabbott was Parliament's licenser of pamphlets in 1647.
- **Full version:** a sheet could go for a licence (safe, but it costs a day and anything hot is refused), or be printed unlicensed.
- **The disguise:** a plain, godly picture on a hot text hides it from a glance (less risk of a warrant, fewer sales); a lurid picture shouts it.
- **Why:** the picture becomes a choice about risk, not only money, and it ties the design stage to the sensation and warrant system.
- **Simpler first step (recommended):** leave out the licence. Only the disguise: one line in the tally, such as "The picture hides it: less risk of a warrant", when a plain picture goes on a sensational or inflammatory text. No new screen or step. The licence can come later if the disguise works.

### 3. Room on the sheet — proposed
- The forme has only so much space. A big picture sells to those who can't read but crowds out the verses; inflammatory texts run longer.
- **Why:** layout becomes a real decision, not just a look.

### 5. Vaguer asks — proposed
- Some customers ask for a mood rather than named things ("something to frighten the godly"); you learn what they meant from how they take it at delivery.
- The subject weighting already supports this.

### 6. Rival sheets on the street — proposed
- If a rival printer's sheet that day has the same picture idea, sales are split; something different stands out.

### 7. Pulling a proof — parked
- Spot a turned letter or a wrong word before printing, or the customer finds it at delivery. Period-true, but a separate small game.

---

## Balance

### Early-week balance — done (2026-12-27)
- Week 1 leans to jobs your box can show, and Hans Brandt's first order is half price (see decisions). Worth watching in play: whether week 2 now feels like a cliff.

---

## Content

### The wild boar — parked
- Left uncut: it's tangled with other figures in its woodcut.

### The Dragon of Wantley and the dancing bear — waiting for the designer
- Both are rough cuts. The designer will tidy them in the cut editor; then their saved edits are applied to the game's files.

### Familiars as animals — partly done
- Every familiar also counts as its animal. Jobs exist for the cat, toad, raven, owl and serpent; none yet for the crow, coney or polecat.

---

## Next up

### The delivered sheet should look like real printed paper — done (2026-12-27)
- The sheet in the delivery report should look like a real broadside: paper, ink and an impression, not a screen drawing.

## Built
(Move ideas here when they're done, with the date.)

- **Cuts wear out (2026-12-27):** a woodcut printed 8 times is worn (warned at 6). It prints speckled and broken, and each worn piece costs the sheet 4 in the hundred. Order a fresh one from Hans Brandt in the Box (blocks can also be recut at your bench). Borders are cast metal and don't wear.
- **Combos to discover (2026-12-27):** ten hidden combos (ECONOMY.judge.secret), each a set of tags, such as a last dying speech (hanged man, gallows, book). The tally names one when you put it together; the first print writes it in your commonplace book, a third page of the Box, where the ones not yet found show a riddle. Their pieces are never out of place.
- **No cutting pieces at your bench (2026-12-27):** pieces are only ordered from Hans Brandt (or taken on approval); the bench cuts emblem blocks only.

## Parked: an engraver's finish over the whole game
Mocked up 27 December (viewer artifact "Type High: engraving look mock-ups"): A stippled paper from the 1634 leaf, B hatching that thickens towards panel edges and stops short of text, C both. The designer said to leave it for now. The mock-up script is tools/mockups/engraving/engrave.js (window.engraveLook({stipple, hatch, edge, cards})).

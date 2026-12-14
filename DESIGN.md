# CUT & COPY (working title)

A point-and-click adventure about a print shop apprentice, built in a crude
16th/17th-century woodcut style. Short design doc — draft for discussion.

## Logline

You're the apprentice in a jobbing print shop. Customers — priests, pamphleteers,
frightened villagers, a magistrate's clerk — commission woodcut images on demand.
You don't draw from life or imagination: you compose each print from a small,
reused stock of carved blocks. What you choose to combine becomes the "evidence"
the next customer brings you, the rumor the town repeats, and eventually what a
court is shown. You are manufacturing the thing everyone later calls true.

## The idea it's built on

Ivins' point (and the Smithsonian piece on witch iconography) is that the
printing press didn't just spread images faster than hand-copying — it
*standardized* them, because workshops reused existing blocks rather than
cutting new ones for every job. The pointed hat, the broomstick, the goat-headed
devil, the familiar — these became "what a witch looks like" largely because
printers kept recombining the same stock parts, not because anyone drew one
from observation. Rumor and image reinforced each other in print.

That's the whole game: the player *is* that mechanism. Not drawing freely, but
assembling from a limited library — and watching the assembled image re-enter
the world as if it were observed fact.

## Setting & role

A single town, a single print shop, a handful of in-game weeks. You are the
apprentice (the master printer appears as a supervising/commissioning figure,
not playable). No magic is ever shown to be real — the game never confirms or
denies witchcraft; it's about image-making and belief, not the supernatural
itself.

## Core loop

1. **Commission arrives.** A customer describes what they want printed —
   sometimes vague ("print what they saw in the woods"), sometimes pointed
   ("print her as the court will want to see her"), sometimes referencing a
   print you made earlier ("like the one you did for the Hopkins pamphlet,
   but worse").
2. **Compose.** Pick a block for each figure/element from your stock
   (head, horns, broom, animal familiar, posture, setting). Arrange them on
   the press bed. Some combinations are locked until "discovered" (carved)
   earlier in the story.
3. **Ink & pull.** Ink the composed block, lay the paper, pull the proof —
   a short tactile beat (the point-and-click "verb" sequence), rendered with
   deliberate print imperfections (uneven ink, registration drift).
4. **Deliver & watch it spread.** The printed sheet leaves the shop and
   surfaces later: pinned to a church door, read aloud, quoted by the next
   customer, or produced as an exhibit. Your specific choices (which familiar,
   how many figures, dancing in a ring or not) are what reappear.

## The block system (core mechanic)

- You own a limited set of carved blocks, organized by category: figures,
  heads/faces, headwear, familiars/animals, props (broom, candle, cauldron,
  horn), setting elements (circle of dancers, trees, church, gallows).
- New blocks are *cut* (unlocked) over the course of the story — sometimes by
  player choice (you can carve something new, which costs time/reputation),
  sometimes forced by a commission that demands an image you don't have yet.
- Reuse is explicitly rewarded, not just permitted: the fastest, cheapest,
  safest path is always to recombine what you already have. Cutting something
  new is slower and riskier (a novel image draws more attention/scrutiny).
  This makes "just reuse the stock witch" the path of least resistance —
  mechanically reproducing the historical dynamic.
- Composition has real narrative weight: the same "witches' sabbath" slot can
  be filled with a crowded ring-dance (implicates many) or a single hooded
  figure with one familiar (implicates one woman specifically). The player is
  choosing who the image points at.

## Consequence / rumor system

- A lightweight state tracker per named villager: suspicion level, and which
  specific visual motifs have been associated with them in print (hat, familiar,
  dancing, etc.).
- Each delivered print updates these states and can unlock/alter later
  commissions, dialogue, and the town's visible mood (crowd scenes, posted
  bills using your actual printed sheets as the background art).
- Arc converges on a trial/hearing late in the game where prints *you made*
  are presented as evidence — framed so the player recognizes their own
  compositional choices being read back as testimony.
- No "good/bad ending" morality meter — the discomfort is meant to come from
  recognizing your own hand in it, not from a score.

## Example scene (sketch)

> A woman comes in, frightened. She wants a print made: her neighbor's cow
> died, and people are already saying it's the widow Alsop's doing. "Print
> what probably happened," she says, "so the constable believes me."
> You have no "cow-killing" block. You do have: a hooded female figure, a
> black cat, a candle, a cauldron. You compose from what's on hand. The proof
> you pull is reused two scenes later — pinned outside the widow's door.

## Visual style

- Pure high-contrast black/white linework, visible crosshatching, deliberately
  "worn" linecuts — matching the reference woodcuts (Hopkins witch-finder
  sheet, sabbath ring-dances, devil-with-poppets, etc.) already gathered.
- All in-game imagery is built from the same finite block library the player
  uses — no bespoke unique art per scene, which is both thematically correct
  and practically sane for scope.
- Print artifacts (ink bleed, slight misregistration, paper grain) as a
  consistent filter/shader rather than per-asset hand work, so it stays cheap
  to produce at volume.

## Scope for a first playable slice (MVP)

- One commission, 4–6 blocks, the ink/pull interaction, one "it comes back
  later" payoff (the print reappears pinned somewhere, or quoted by a new
  customer).
- No branching trial yet, no full town state tracker — just prove the loop
  (compose → print → it returns changed-in-meaning) feels right.

## Tech approach (proposed)

- Browser-based (HTML/CSS/JS or a lightweight canvas lib), so it's easy to
  share a build/prototype early and iterate visually alongside you supplying
  assets.
- Block assets as simple PNG/SVG layers with a declarative "recipe" per scene
  (JSON: which slots, which unlocked blocks fit, what state it writes).
- Keep the engine dumb — the content (commissions, dialogue, which prints
  unlock what) should live in data files, not code, since you'll be driving
  story/content and I'll be driving the engine.

## Open questions for you

1. Does "Cut & Copy" work as a title, or do you have one in mind already?
2. Town-and-cast scale: one tight story (handful of named characters) or
   more of a sim with many villagers?
3. Do you want the trial/consequence arc as a hard endpoint, or more of an
   ongoing pressure that the MVP doesn't need to resolve?
4. Will you be supplying the block art (scans/redraws of period woodcuts) or
   do you want me to generate placeholder blocks to prototype the mechanic
   first?

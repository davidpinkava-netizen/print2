# TYPE HIGH (working title) — a print-shop simulator

Pivot from the "Cut & Copy" rumor-mechanic concept toward a grounded
craft/management sim. See [RESEARCH-printshop.md](RESEARCH-printshop.md)
for the historical basis everything below is built on.

## Setting & premise

**London, the 1640s.** You run a small jobbing print shop during the Civil
War pamphlet boom — the real peak of English cheap print, and the years
Matthew Hopkins was active. The Stationers' Company licenses printing and
can seize an unlicensed press; that's a real mechanic, not flavor text.

## Player role

You are a working printer who still does the work with your own hands —
the actual production steps (see below) are the core gameplay, not something
delegated away. As the shop succeeds, you can afford to **hire a journeyman
compositor or a block-cutter**, who then handle specific steps for you on
future jobs (faster throughput, frees you to run more jobs at once) — but
nothing stops you from still doing a job yourself. Early game, you have no
choice but to do it all; later, delegation is a purchased convenience, not
a forced change of genre.

## The core loop: fulfilling one commission

A customer (an NPC drawn from real period trade: a stationer, a hedge-
preacher, a ballad-monger, a trial clerk, a licenser) arrives with a job:
a type of sheet, required content, a price, and — for the riskier jobs —
no license.

Every commission runs through the real production sequence, each step a
distinct interaction at its own station in the workshop:

1. **Design** — sketch the commissioned image, or pull a block you already
   own from storage instead (faster/cheaper, but it's not a perfect match
   to what was asked for — the "Cut & Copy" stock-image idea survives here
   as an honest economic choice, not a gimmick).
2. **Cut** — if a new block is needed, carve it at the bench. Carving costs
   time and risks a slip (ruining the block) if rushed.
3. **Compose** — set any text from the type case into a composing stick.
4. **Impose & lock up** — arrange block and type into the chase, wedge the
   quoins tight — the **forme**.
5. **Ink** — work the ink balls over the forme. Too little and the pull is
   pale; too much and it blurs — real printers' judgment, made playable.
6. **Pull** — lay the damp paper on the tympan, fold the frisket down, run
   the bed under the platen on the rounce, pull the bar. One pull stands
   for the whole run (see scope note below) and produces the proof.
7. **Deliver** — hand over the sheet, get paid. If the job was unlicensed
   and scandalous (a witch pamphlet, a libel), there's a chance the
   Stationers' Company comes looking afterward.

## Risk layer

Legitimate jobs (almanac pages, proclamations, religious sheets) are safe
and modest. Ballads sit in between — cheap, constant, low risk. The
"wonder" trade — monstrous births, comets, executions, and witch-trial
reports — pays far better and is exactly what the 1643 Ordinance targeted
as "scandalous and lying Pamphlets." Taking one without a license is a real
bet: a search, a fine, confiscated stock, or your press sealed, weighed
against a payout no safe job matches.

## Progression

Money buys, roughly in order: better carving tools (fewer ruined blocks,
faster cuts), a fuller type case (bigger/fancier text jobs become possible),
a second press (run two jobs in parallel), a hired compositor or
block-cutter (offloads one step per job, for a wage), and eventually a
cleaner standing with the Stationers' Company (lower risk on borderline
jobs). Block storage is itself a visible, growing asset — the shop
literally gets more woodcuts on its shelf the longer you run it.

## Scope for the first prototype

One commission, start to finish, through all seven steps, at a real
workshop backdrop (Jost Amman's "Der Buchdrucker," 1568, or Abraham Bosse's
"Imprimerie," c.1642 — both public domain, both legible enough to hang real
clickable stations on). No economy, no risk layer, no progression yet —
just prove that doing the actual historical steps, one station at a time,
is satisfying on its own before layering commissions and money on top.

## Commissions & economy — as built (prototype2)

> Superseded by the rework in [DESIGN-rethink.md](DESIGN-rethink.md). This
> describes the earlier version, kept in git history.

All numbers live in `data/type-high-content.js`; money is in pence
(12d = 1s, 20s = £1).

- **The season:** 6 weeks of 6 working days (4 before progression existed). One job takes one day; cutting a
  new block adds a day at the bench. "Shut the shop" passes a day idle.
- **The counter:** three customers wait at a time, drawn by weight from ten
  templates (ballads common, witch pamphlets rare). Each has a deadline;
  expired ones leave, and new ones arrive each morning.
- **Rent:** 14s every Saturday night. Can't pay → the press is distrained,
  game over. Start with 10s and one inherited block (the old Devil).
- **Pay:** each template has a full price, paper cost, deadline and licensed
  flag. Unlicensed jobs (wonders, witch pamphlets, some ballads) pay best.
- **Blocks = the Cut & Copy idea, as economics.** Each commission *wants* a
  block, and *accepts* stand-ins at a share of the pay: a witch pamphlet will
  take the Devil at 80%; a ballad takes any picture at all (true to period
  practice); a proclamation takes only the arms. Cutting the right block
  costs 2s of boxwood and a day, and then it sits on your shelf for good.
- **Ink quality** docks pay: pale −15%, blotted −10%.

## The risk layer — as built (prototype2)

> Superseded by the rework in [DESIGN-rethink.md](DESIGN-rethink.md). This
> describes the earlier version, kept in git history.

Grounded in the Stationers' Company's search powers and Parliament's 1643
Printing Ordinance ("scandalous and lying Pamphlets"). Tuning lives in
`ECONOMY.risk`.

- **Notice (0–100)** — how much Stationers' Hall has heard of your shop,
  shown at the counter as Unremarked / Talked of / Watched / Marked. Each
  unlicensed job adds its `risk` (unlicensed ballad 10, comet 25, witch
  pamphlets 35–40). It fades 6 a day; each licensed proclamation knocks
  off 6 more.
- **Licensing is a choice, not a given.** An unlicensed job can usually be
  entered at the Hall first: 6d fee, a day waiting on the licenser, and his
  cuts leave it worth 3/4. No notice drawn. Some jobs (the anonymous
  *True Relation*) no licenser would pass: those go out bare or not at all.
- **Searches.** Each morning the searchers may come; the chance grows with
  notice above 15 (0.8% per point, at most 60%). They only find you out if
  unlicensed sheets of yours are still about (printed in the last 6 days).
  Nothing found → notice drops 25.
- **Getting caught escalates:**
  1. Copies burned, a 10s fine, and the **block it was printed from is
     seized**. Losing the old Devil hurts; that's the point.
  2. A £1 fine, the block seized, and the **press sealed** for 2 days.
  3. The **press is broken up**. Game over.

  Notice resets to 30 after each raid.
- **Bribery.** 5s to the searcher works 60% of the time. If it fails and
  they find something, the fine is 1.5×; if it fails and they find nothing,
  your notice goes *up*.
- **Balance check** (simulated before progression, 4-week season, 3,000
  seasons per strategy):
  - Only legal work: survives ~95% of seasons, ends with ~20s.
  - License what can be licensed, take the unlicensable bare: survives
    ~85%, ends with ~28s.
  - Take everything bare, ignoring notice: survives ~48% and is broken up
    ~18% of the time, but ends with ~30s when it survives.

  A player who watches their notice should do better than the last of these.
- **Testing:** open `prototype2.html?debug` to reach the game state from the
  console as `window.__typeHigh.G` (e.g. set `G.heat`).

## Progression — as built (prototype2)

> Superseded by the rework in [DESIGN-rethink.md](DESIGN-rethink.md). This
> describes the earlier version, kept in git history.

"The Shop" panel at the counter. Definitions live in `UPGRADES` in
`data/type-high-content.js`. Wages are paid with the rent on Saturday;
anyone on wages can be let go again.

| Improvement | Price | What it does |
|---|---|---|
| Journeyman Compositor | 5s a week | Sets your type (the compose step is done for you), and sets and pulls one job of his own each day. That job has to be doable today, with a block on the shelf or cut by your cutter. His rushed pulls on your press come out pale or blotted about 45% of the time. One more customer comes to the counter. |
| Second Press | £1 4s, needs the journeyman | A press of his own: his ink comes out clean far more often. One more customer comes to the counter. |
| Fuller Type Case | 12s | Unlocks three commissions: a licensed newsbook (*A Perfect Diurnall*, frequent), a licensed treatise on witchcraft, and a royalist pamphlet that no licenser would pass (pays £1, draws the most notice of anything). |
| Block-Cutter | 3s a week | New blocks can be cut by him with no extra day (boxwood still 2s). You can still cut your own at the bench. |
| Freedom of the Company | £1 | Licences are granted the same day, and searches start 15 points of notice later. |

Why the journeyman pays on his own: composing was the bottleneck of a
period shop, and a common press could keep up with more than one
compositor. The first, purely convenience version (he only set your type)
lost money in every simulation, so he now adds throughput. With a single
press the extra work just isn't there, so each worker brings in a customer.

**Balance check** (simulated, 6-week season, 2,000 seasons per row; the
buyer purchases the next improvement once it can keep a week of rent and
wages in hand):

| Strategy | Buys | Survives | Broken up | Purse at the end |
|---|---|---|---|---|
| Legal only | nothing | 95% | 0% | ~31s |
| Legal only | journeyman | 94% | 0% | ~52s |
| Legal only | everything | 93% | 0% | ~35s |
| License what can be licensed | nothing | 80% | 6% | ~42s |
| License what can be licensed | journeyman | 72% | 15% | ~72s |
| License what can be licensed | everything | 54% | 26% | ~84s |

Growth multiplies exposure: a shop with two pairs of hands prints twice the
unlicensed sheets, and the Hall notices. That tension is intended; the
Freedom of the Company is its counterweight. Not built yet: better carving
tools, and selling or lending blocks to other shops.

## Cutting repetition — as built (prototype2)

> Superseded by the rework in [DESIGN-rethink.md](DESIGN-rethink.md). This
> describes the earlier version, kept in git history.

A season is 20–30 jobs, and running every one through the full press room
would wear thin. Two period-true shortcuts:

- **Standing type.** A heading you (or your journeyman) have set stays
  locked up and ready, as real shops kept standing formes for recurring
  work. The next job with that heading skips composing. There are 3 chases
  to keep headings in, or 5 with the fuller type case; setting a new
  heading distributes the oldest back into the case. Offer cards mark
  "Type standing", and the counter shows what's standing.
- **Routine runs.** A job whose heading is standing, with a block on the
  shelf (or cut by your block-cutter), can be "run as routine": straight to
  delivery, no press room. It still takes its days on the calendar; it saves
  clicks, not time. Its ink is done by habit, and the chance it comes out
  good is your own record at the ink balls, (good + 1) / (runs + 2), kept
  between 45% and 95%. Careful hand-inking early pays later.

In simulation, a player who ignores standing type still finds it on ~41% of
their own jobs (the journeyman's jobs are already hands-off). A player who
favours repeat customers can make most of the season routine, at the cost
of choosing jobs for convenience rather than pay. New headings, and
anything cut at your own bench, always go through the press room.

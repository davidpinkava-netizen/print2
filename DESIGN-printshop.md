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

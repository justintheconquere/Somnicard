# Computer opponent design and measurements

## opponent-4: Advanced level uses pre-solved preflop charts (2.2.0)

- The Advanced level acts at chart frequencies in spots covered by the short-stack (≤15 BB) all-in chart and the 100 BB opening chart; style only adjusts marginal hands. Beginner and Standard are unchanged. See [strategy doc](strategy.md).
- When checked to in a multi-player pot, bluff and semi-bluff frequencies shrink by the square root of the number of opponents (previously they shrank linearly with the count, which made almost all bets in multi-player pots value bets). Same-deal comparison: new vs old version at 6-handed tables +1.2 [−12.6, +15.1] BB/100 (9000 hands), strength unchanged.

Same-deal comparison (`tools/benchmarks/duel.gd`, seed 515151, heads-up 100 BB, 20,000 deal-order blocks per group, 40,000 hands):

| Opponent | opponent-4 Advanced BB/100 | opponent-3 Advanced (reference) |
|---|---|---|
| Old Advanced (opponent-3) | +16.1 [+9.6, +22.5] | 0 |
| Standard | +41.8 [+33.2, +50.4] | +29.9 [+23.3, +36.6] |
| Beginner | +143.1 [+131.0, +155.2] | +124.8 [+113.3, +136.4] |

In-game "Settings → Computer Opponents" measurements were re-run for opponent-4: fixed seed 11102601, 2 / 4 / 6-handed tables × 50 / 100 / 200 BB, 14,976 hands in total ([2.2.0 evaluation record](benchmarks/arena-2.2.0.json)). These grouped samples are small: of the nine paired intervals for Advanced minus Standard, only the 4-handed / 100 BB group is above zero (+126.0 [+9.5, +242.6]), and the rest include zero; the same-deal comparison above is more sensitive.

### Exploit probes (`tools/benchmarks/probes.gd`)

A probe computer changes only one fixed play pattern on top of a given level:

- 3-bet any two cards;
- bet two-thirds pot every time it is checked to on every street;
- never fold and never raise postflop;
- fold to any postflop bet;
- min-raise every time it faces a bet;
- open-shove with the top 40% of starting hands when first in.

The probe and an unmodified version each play the same deals with the same seat rotation; their difference is the BB/100 the pattern wins or loses relative to normal play. A positive difference means opponents have a leak against that pattern.

Baseline measurements (opponent-3, probe based on Standard, 600 deal-order blocks per cell; the "min-raise every time" probe had a defect at the time and was discarded and re-measured):

| Fixed pattern | 6-handed vs Beginner | 6-handed vs Standard | 6-handed vs Advanced |
|---|---|---|---|
| 3-bet any two cards | +70.7 [−2.0, +143.5] | +21.9 [−38.9, +82.6] | −7.2 [−59.7, +45.4] |
| Bet when checked to | −76.9 [−147.3, −6.5] | −46.5 [−82.5, −10.4] | +17.2 [−12.7, +47.2] |
| Never fold | −254.4 [−328.9, −179.8] | −36.1 [−72.3, −0.0] | −19.3 [−47.5, +9.0] |
| Fold to any bet | −207.7 [−274.1, −141.2] | +9.4 [−30.2, +49.0] | +67.9 [+33.4, +102.4] |
| Open-shove top 40% | −250.6 [−382.9, −118.3] | −57.2 [−115.2, +0.8] | −15.0 [−69.7, +39.8] |

- Against Beginner, "3-bet any two cards" is close to significant. This is an intentionally kept casual-player weakness: Beginner is easily scared off by 3-bets.
- Against Advanced, "fold to any bet" has a significantly positive difference. Re-running with the probe based on Advanced (opponent-4, 500 blocks) turns this into −14.3 [−41.9, +13.3], not significant. So the earlier positive difference mainly showed that Standard calls Advanced's bets too much, not that Advanced has a leak.
- Advanced still punishes "never fold" (−207.2 [−258.3, −156.2]) and "always bet" (−42.0 [−89.2, +5.3]).
- Heads-up, nothing is significant except that "min-raise every time" clearly loses money.

These conclusions apply only to this game's computer players, not real people.

## opponent-3: Advanced level improvements (2026-10-31)

Advanced has two changes; Standard and Beginner are unchanged:

- Postflop equity simulation increased from 160 to 320 runs, making range-weighted estimates more stable.
- Heads-up button opens wider (opening threshold 0.41 → 0.32). The old range folded too many profitable hands on the heads-up button.

Evaluation uses the new `tools/benchmarks/duel.gd`: the candidate and opponent each play the same deals and swap seats, and random numbers are aligned by relative seat so luck and sampling noise largely cancel; with the same 40,000 hands, intervals are much narrower than the 1.6 paired design. Each group is 20,000 deal-order blocks, 40,000 hands, 100 BB, no rake; intervals are block-level 95% normal approximations.

| Advanced version | vs old Advanced | vs Standard | vs Beginner |
| --- | --- | --- | --- |
| opponent-2 (old) | 0 | +14.3 [+8.0, +20.7] | +112.3 [+101.3, +123.2] |
| opponent-3 (new) | +14.5 [+9.8, +19.3]; another seed set +13.9 [+9.6, +18.2] | +29.9 [+23.3, +36.6] | +124.8 [+113.3, +136.4] |

Changes tried in the same experiments and not adopted: removing random skipping of value bets, falling back to standard rules when the model does not bet, wider big-blind defense, tighter multi-player pots, lowering the calling threshold (-7.4, clearly worse), adding 1/4, 1/2, and river 1.5× bet sizes (-5.2, worse), flop continuation betting (no difference). All conclusions apply only to these three levels of computer players, not human skill or GTO exploitability.

Reproduce:

```powershell
& $GodotExe --headless --path . --script tools/benchmarks/duel.gd -- --candidate=res://scripts/poker/local_bot.gd --level=2 --vs-level=1 --players=2 --blocks=20000 --seed=515151
```

`--candidate` points to a script with the same interface as `local_bot.gd`; the opponent is fixed to the `--vs-level` of the current `local_bot.gd`; `--players` accepts 2–9, and the candidate sits in each seat in turn.

In-game "Settings → Computer Opponents" evidence was re-measured for opponent-3 (fixed seed 11102601, 21,312 hands, [2.1.2 evaluation record](benchmarks/arena-2.1.2.json)); run `tools/benchmarks/arena.gd -- --out=res://.local/arena-<version>.json` then `python tools/benchmarks/summarize_arena.py <version>` to generate `data/arena-evidence.json`. These per-table-type, per-depth groups have small samples; of the nine paired intervals for Advanced minus Standard, two groups (9-handed / 50 BB, 9-handed / 200 BB) are above zero and the rest include zero; the same-deal comparison above is more sensitive.

## 1.11 additional measurements and local evaluation tools

This round keeps the `opponent-2` strategy and adds an independent sample of 21,312 hands with fixed seed 11102601. The three Balanced-style levels each face a Balanced Standard lineup, covering 2 / 6 / 9-handed, 50 / 100 / 200 BB, and all seat rotations; the 9-handed / 100 BB Passive-leaning and Aggressive-leaning styles are also tested. Raw block returns, approximate intervals, behavior stats, and paired Advanced-minus-Standard intervals are saved in the [1.11 evaluation record](benchmarks/arena-1.11.0.json).

No tuning was done based on final results this round. Seven of the nine Advanced-minus-Standard intervals include zero, and two short-stack groups show a positive difference; with no multiple-testing correction, we still cannot claim Advanced is generally stronger. The new fixed-lineup test differs from the 1.6 paired / mixed-table design below and samples are not merged directly. See [method, entry points, and boundaries](version-history.md) for details.

In-game "Settings → Computer Opponents" shows this version's built-in measurement results; evaluation scripts stay in development tools under `tools/benchmarks/`. The following keeps the original 1.6 evaluation.

The three levels represent different decision logic. opponent-3's same-deal comparison shows strength in the order Beginner, Standard, Advanced, so Advanced is no longer labeled experimental; the historical 1.6 tables below still keep the "experimental" mark from that time. There is no human comparison data, so these cannot be converted into human ranks, cash-game levels, Elo, or professional skill; nor can these win rates be extrapolated to real games.

## The three levels' logic

| Level | Preflop | Postflop | Intentionally kept limitations |
| --- | --- | --- | --- |
| Beginner | Wide entry, very weak position effect, few voluntary raises | 24 uniform range simulations, estimation noise, loose calls, coarse hand-type betting | Simulates the calling habit and weak position awareness common to casual players; not random button mashing |
| Standard | Tightens ranges by position, call price, and raise count; raises strong hands | 72 range-weighted simulations from public actions, accounting for position realization, draws, and multi-player pots, with explicit value / draw betting rules | Only local heuristic decisions; no search into future streets |
| Advanced | Applies position and price thresholds more consistently; wider heads-up button opens; short-stack adjustments, a few suited-ace reraises | 320 weighted simulations (160 for opponent-2); compares 1/3, 2/3, full-pot sizes with a one-round response approximation; separately caps value bet, semi-bluff, and pure bluff frequencies | Response model not calibrated on human data; no search over reraises or later streets; complex side pots fall back to heuristic strategy |

All levels see only their own hole cards, current community cards, public actions, chips, and legal actions. With the same known information, changing other players' real hole cards does not change the output. When effective sample size is low, it shrinks toward a uniform range; more samples does not mean stronger. Only draws in which private cards actually participate are used for the level's own semi-bluff judgment.

Advanced's raise EV uses an assumed call probability, caller hand strength, and expected contribution, with an uncertainty discount. The correlations among call probability, future equity realization, and expected contribution are all approximations; even for a single round it is not an exact optimal solution. It cannot be used to claim full GTO or exploitability guarantees. Teaching uses independent advisor / CFR modules and has not been replaced by computer strategy.

## Action styles and per-seat settings

Passive-leaning / Balanced / Aggressive-leaning are independent of difficulty: they mainly control entry, raising, marginal pressure, and bluff frequency. Aggressive does not automatically get stronger hands, and Passive-leaning does not mean low difficulty. Styles do not directly raise all calling probabilities.

On the table setup page "Opponents / Settings", or during a hand tap a computer seat → Configure this opponent. Computer seats 1–8 can each be set; seats following the default update with the global difficulty, while individually assigned seats are unaffected. Changes take effect from the next computer action; Cancel and Back discard the draft; changing the player count keeps temporarily unused configs. Saves keep the inheritance relationship, and history stores the event boundary of each config change; review display and training replay use the configuration at that moment and do not read later changes. When old records have no metadata, training uses the current config.

## Frozen evaluation design

- 100 BB starting effective stack, blinds 5/10, no ante, no rake, stacks reset every hand; does not include tournament ICM, persistent table profiles, or eliminations.
- All heads-up pairings among the three levels, plus each level against a frozen 1.5.0 Standard computer. For each independent deal order, both players swap seats; the two results form one block. 2,048 hands per HU pairing.
- 6-handed tables with two of each level, 9-handed with three of each, all Balanced style. Each deal order rotates through the three levels so each level covers every position; 3,072 hands per table type.
- 1,024 independent deal-order blocks, 18,432 hands total, fixed seed 760001. Development tuning used only 16 / 512 blocks of seed 11111, fixing an overly high pure-bluff frequency; the strategy was not adjusted further based on final test results.
- A separate 128-block 9-handed mixed-style test with seed 97000001, one of each difficulty × style, rotated nine times, 1,152 hands total. Used to describe style behavior, not to rank styles by strength.
- Intervals are approximate Student t 95% intervals computed over independent deal-order blocks, keeping correlation of rotations within the same deal order. Multiple groups are descriptive comparisons without multiple-testing correction. Net return is in BB/100, positive means profit. Behavior stats are per player-hand and include hands where the player only posted blinds; VPIP is voluntary preflop calls / raises, PFR is preflop raises.
- Poker returns have high variance; a few wins or losses cannot rate skill. See [the original AIVAT paper](https://poker.cs.ualberta.ca/publications/aaai18-burch-aivat.pdf). This project uses paired rotation and block-level intervals and **does not implement AIVAT**.

## Complete heads-up results

| Comparison (former's return) | BB/100 [95% interval] |
| --- | --- |
| Standard vs Beginner | +84.1 [+37.5, +130.7] |
| Advanced vs Beginner | +83.7 [+35.1, +132.4] |
| Advanced vs Standard | +7.9 [-20.5, +36.2] |
| Beginner vs old Standard | -52.5 [-83.0, -22.0] |
| Standard vs old Standard | -6.7 [-33.0, +19.7] |
| Advanced vs old Standard | +11.5 [-13.9, +36.9] |

Standard and Advanced both show positive evidence against Beginner; the Advanced vs Standard interval crosses 0. The new Standard / Advanced vs old Standard intervals also cross 0, so we cannot claim the new version's decision returns stably beat the old version.

## Multi-player mixed tables

| Table type | Level | BB/100 [95% interval] | VPIP | PFR |
| --- | --- | --- | --- | --- |
| 6-handed | Beginner | -177.4 [-221.5, -133.3] | 48.2% | 15.2% |
| 6-handed | Standard | +69.1 [+32.5, +105.7] | 20.5% | 14.5% |
| 6-handed | Advanced (experimental) | +108.3 [+71.2, +145.5] | 19.3% | 13.7% |
| 9-handed | Beginner | -184.7 [-225.3, -144.2] | 48.5% | 15.3% |
| 9-handed | Standard | +104.5 [+71.8, +137.2] | 16.1% | 10.5% |
| 9-handed | Advanced (experimental) | +80.2 [+51.2, +109.3] | 16.2% | 11.1% |

Same-block paired "Advanced minus Standard" differences:

- 6-handed: +39.2, 95% interval [-19.8, +98.3] BB/100.
- 9-handed: -24.3, 95% interval [-70.9, +22.4] BB/100.

Both levels can profit from Beginner opponents' leaks, which does not mean the same win rate against real players; the mean order also differs across table types.

## Style measurements (nine configurations at one table)

| Level | Style | Player hands | VPIP | PFR | Postflop aggression share* |
| --- | --- | --- | --- | --- | --- |
| Beginner | Passive-leaning | 1152 | 43.1% | 6.9% | 26.7% |
| Beginner | Balanced | 1152 | 47.9% | 15.4% | 47.3% |
| Beginner | Aggressive-leaning | 1152 | 51.0% | 20.1% | 65.6% |
| Standard | Passive-leaning | 1152 | 15.1% | 7.9% | 61.9% |
| Standard | Balanced | 1152 | 15.2% | 10.5% | 75.4% |
| Standard | Aggressive-leaning | 1152 | 18.7% | 14.1% | 73.1% |
| Advanced (experimental) | Passive-leaning | 1152 | 14.6% | 8.5% | 65.7% |
| Advanced (experimental) | Balanced | 1152 | 16.8% | 11.1% | 67.2% |
| Advanced (experimental) | Aggressive-leaning | 1152 | 17.1% | 12.8% | 64.6% |

*Postflop aggression share = bets / raises ÷ (bets / raises + calls); excludes checks and folds, so it is not a share of all actions. Actual spots change with opponent actions, so whole-session stats cannot be treated as a strict causal effect on identical spots. There is also a matched-decision test on the same KQo open, 400 common random seeds × three levels × three styles, verifying raise frequency Passive-leaning < Balanced < Aggressive-leaning for all three levels.

## Reproduce and next steps

```powershell
& $GodotExe --headless --path . --script tools/benchmarks/opponents.gd -- --blocks=1024 --seed=760001 --out=res://.local/opponents-holdout.json
& $GodotExe --headless --path . --script tools/benchmarks/opponents.gd -- --styles --blocks=128 --seed=97000001 --out=res://.local/opponents-styles.json
python tools/benchmarks/report.py
```

`$GodotExe` is the local Godot 4.7.2 console path. Raw block results and code digests are saved in [strength results](benchmarks/opponents-1.6.0.json) and [style results](benchmarks/styles-1.6.0.json). Fixed strategy, same Godot version, seed, and machine architecture reproduce the experiment; runtime is not guaranteed to match.

Automated tests cover 2–9 players, unequal stacks, short-stack all-in, legal bets, chip conservation, hidden-information isolation, private-card draws, settings drafts, inheritance / restore, historical config time boundaries, and training. Desktop action timing is only for local performance observation and does not represent Android timing; real touch and long-run performance still need device feedback.

Next steps are to keep validating the difference between Standard and Advanced on new frozen samples, 50 / 200 BB, more fixed baselines, and manually reviewed spots. Human skill calibration needs voluntarily provided game data or controlled human matches, then comparisons of behavior and returns by position, depth, and player count; such data does not exist yet.

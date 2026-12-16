# Offline ranges, strategy, and teaching

## 2.2.0: pre-solved preflop charts and turn solving

From 2.2.0 each table seats at most 6 players. The four parts below are used only within their stated scope; outside that scope the coach falls back to heuristic advice and states "GTO solve not run for this spot" in the status line.

| Part | Scope | Method | Accuracy / limitations |
|---|---|---|---|
| Short-stack all-in equilibrium | Preflop, effective stack ≤15 BB, first to enter the pot or facing a single all-in with no callers yet | Pre-solved: chip EV, equal stacks, only all-in / fold (first entrant) or call / fold (later players), 5000 iterations of fictitious play | Heads-up is a complete all-in game equilibrium; for 3–6 players assumes at most one caller. In-model exploitability ≤0.0013 BB |
| Preflop 100 BB approximate equilibrium | Effective stack 70–140 BB, hands still follow the "open → 3-bet → 4-bet → all-in" line (no limp or cold call) | Pre-solved abstract game, CFR+ for 3000 iterations | The pot is always heads-up; postflop is not expanded and is valued under a "win-rate realization" assumption (see below). In-model exploitability ≤0.0002 BB; this only says the abstract game is near equilibrium |
| Turn abstract CFR | Turn with two players left, legal action, no side pots | Computed on-device, vector-form CFR+ | Turn 5 sizes × 5 river representatives × 4 sizes (fine: 8 cards × 5 sizes); each street allows check / two-thirds pot / all-in, facing a bet allows a pot-sized raise or all-in. Exploitability target is 2% of the pot |
| River abstract CFR | Same as 1.9 / 1.11 | See below | See below |

### Offline solving tools

Under `tools/solvers/` are Node.js scripts that run only during development and are not included in the app package:

- `poker.mjs`: hand ranking, identical to `scripts/poker/fast_rank.gd` (`check_rank.gd` writes 20,000 random hands and `check_rank.mjs` checks them hand by hand, 0 differences).
- `preflop_equity.mjs`: all-in equity for 169 × 169 starting-hand classes, 60,000 samples per cell, maximum standard error per cell 0.20%. Check values: AA vs KK 82.0%, AKo vs 22 47.5%, 72o vs AA 11.9%, AKs vs QQ 46.1%, AKo vs QQ 43.4%. The equity table is kept only in `.local/` and is not included in the app package.
- `pushfold.mjs` → `data/pushfold.json`; `preflop.mjs` → `data/preflop.json`.

### Short-stack chart compared with published charts

Compared with the heads-up, no-ante Nash push-fold chart published by PokerStrategy: small blind push rate at 9 BB 60.0% (published 58.7%), 10 BB 58.3% (56.6%), 11 BB 54.5% (54.4%); big blind call at 9 BB 40.6% (42.7%). Differences are only in marginal hands: the published chart calls Q5s, Q4s, J7s, T9o, 98s, while this chart folds or calls them at low frequency; for these hands the EV difference between calling and folding is less than 0.05 BB. Possible sources are sampling error in the equity table and different card removal handling.

### The "win-rate realization" assumption in the preflop charts

A called pot is not played any further: when the in-position player's all-in win rate is e, that player takes e^a / (e^a + (1−e)^b) of the pot and the other player takes the rest. For a single-raised pot a = 1.15, b = 1.45; 3-bet and 4-bet pots shrink toward 1 proportionally; all-in pots use raw win rate. An exponent above 1 means weak hands realize less, and b > a means position has an advantage.

This assumption was chosen to approximate published realization estimates; it is not solved for. An initial attempt used "split the pot by win rate + a small position bonus", which produced UTG opening 40% and the player right after the opener never folding - clearly distorted, and was dropped. With the current assumption, 6-handed opening rates are UTG 18%, HJ 22%, CO 28%, BTN 39%, SB 46%; the big blind calls 45% and 3-bets 13% against a button open.

### Computer players and styles

Advanced computer players act at chart frequencies in spots covered by the charts. Aggressive-leaning style raises more often with hands where "raise EV is within 0.25 BB of the best option"; passive-leaning style turns some raises into calls (a limp when first in); clear raises and clear folds in the chart are unaffected by style. Beginner and Standard computer players do not use these charts.

### Hand reading adjusted by opponent difficulty

The coach refers to the difficulty shown on the seat:

- Beginner computer ranges are widened by p^0.5.
- Advanced computer preflop actions are read directly from opening-chart frequencies, with a 3% floor to allow for style drift.
- Standard computer unchanged.

Accuracy is measured by `tools/benchmarks/range_calibration.gd` against this game's computer players: at each postflop decision point for the player, it checks whether the opponent's real hole cards fall within the 50% / 80% ranges the model considers most likely. Results are written to `data/range-calibration.json` and shown in the coach's detailed mode.

2.2.0 measurement results (1200 hands per level × 2-handed and 6-handed tables; "information" means bits beyond a uniform guess):

| Computer read | Before adjustment: 50% / 80% range hit | After adjustment: 50% / 80% range hit | Information after adjustment |
|---|---|---|---|
| Beginner | 35–36% / 64–65% | 46–50% / 81–83% | 0.19–0.32 bit |
| Standard | 50–54% / 85–90% | 51–53% / 86–89% | 0.76–1.04 bit |
| Advanced (preflop from opening charts) | Heads-up 28% / 62%, 6-handed 54% / 82% | 66–70% / 90–91% | 1.11–1.90 bit |

Reads on Advanced computer players are now slightly conservative, with clearly more information. Predicted shares for strong, medium, draw, and air hands are all within a few percentage points of actual occurrence.

## 1.11 current expansion

The river tree adds one-third pot, half pot, full pot, and effective all-in, covering min / half-pot / pot / effective all-in reraises. Standard: 8 sizes, 64 range samples, at most two aggressions; fine: 12 sizes, 96 samples, at most three aggressions (including aggressions already made). The interface runs in timed segments and lets you continue fine calculation on demand; reaching the budget is not the same as convergence, and non-converged results are not graded as wrong by frequency.

An independent sequence-form linear program checks three fixed spots × two precisions; best-response computation agrees with the in-model exploitability reported by CFR to 1e-6. See [data](benchmarks/river-reference-1.11.0.json) and [the 1.11 method and boundaries](version-history.md). Some spots are still not converged after the full iterations. The check validates only the same abstract game, not empirical ranges, bucketing error, or full poker strategy.


Computer play was rebuilt in 1.6.0; see [Opponent design](opponents.md) for the current implementation and objective evaluation. The following keeps the notes on ranges, the teaching solver, and earlier evolution.

## Product boundaries

The user chose an offline-first phone product and requires approximate methods and their support scope to be clearly labeled. This version provides verifiable range computation and a finite-game solving foundation; it does not claim to be a professional-grade full Texas Hold'em GTO engine.

| Capability | Current implementation | What cannot be claimed from it |
| --- | --- | --- |
| 2–6 player range inference | Posterior weights for each legal two-card combo; position, starting depth, public actions, bet sizes, board at that time | Accurate hand reading calibrated on real-player data; cross-hand opponent profiles |
| Range equity | 1600 valid joint deals; ties and side-pot eligibility; sampling error | Actual EV for the whole hand, equity realization of future bets |
| River strategy | Finite zero-sum game between two active players, CFR mixed strategy and best-response exploitability | Full HU NLHE GTO, multi-player Nash strategy |
| Computer play | Three independent strategy levels and per-seat style; 24/72/160 postflop samples, Advanced compares a limited one-round betting response; shrinks with low effective sample | Human ranks, solver-level opponents, or a long-term win-rate guarantee |
| Teaching | Computed results, reasons, range grid, comparison with historical actions, two independent switches | Automatically judging the optimal action, or rating skill from single-hand results |

## Range inference

Implementation: `scripts/poker/range_model.gd`. The initial deal is uniform; merely sitting in an early position does not mean a player is more likely to hold good cards. Position affects the likelihood of taking an action.

For each opponent who has not folded, for every two-card combo that excludes known hole cards / community cards:

`posterior weight ∝ uniform prior × Π P(public action | hypothetical hole cards, public context at the time of that action)`.

Context is rebuilt event by event, including pot before the action, call cost, raise increment, number of raises so far on that street, and number of players not folded at that time. Preflop uses position, both players' initial effective depth, and starting hand strength; postflop uses hand type, kickers, whether the hand relies on a board pair, and flush/straight draw features. Weak hands always keep a small probability so one raise never sets bluff probability to zero.

These likelihoods are **explicit empirical priors**, not yet calibrated on a real-player database. Only the current hand's ranges are updated; there are no long-term player profiles, exact draw equity, continuously evolving stack-depth strategy, or bunching correction for cards held by folded players. The model outputs a hypothesis, not known truth.

The range grid shows 169 hand classes, s for suited and o for offsuit. The class probability is the sum of weights of the remaining legal combos in that class; the color is the average weight per remaining legal combo. The post-blocking legal combo count is used for color normalization. The effective combo count is `1 / Σp²`, expressing concentration, not the count left after forcibly deleting weak hands.

## Equity and input isolation

Implementation: `scripts/poker/advisor.gd`.

- Allowed input: your two hole cards, current community cards, position, public chips and legal actions, public actions before the current step.
- Not allowed: other players' real hole cards, the shuffled deck, later actions, later community cards, the final winner.
- Public actions are rebuilt from a field whitelist, and stop if a new street beyond the current board is found; history replay rebuilds a strict event prefix with the rules engine. The cache includes the model version and public actions, so results from an old random range cannot be reused.
- For each opponent, cards are drawn **independently** from that opponent's range. If any hole cards collide, the whole deal is discarded and resampled; this samples the joint distribution of the product of ranges conditioned on no collisions, avoiding the bias of sequential conditional sampling by seat order.
- Once opponent hole cards are fixed, unrevealed community cards are drawn uniformly; each side pot is evaluated for eligibility and split separately. Excessive collisions fail explicitly rather than being quietly patched with another biased sampling method.

The 95% conservative sampling error describes only the finite number of simulations and does not include range model error. The call net value equals "expected amount returned assuming no further betting − current call cost"; it is not the optimal return for the whole hand from here. Raise advice in non-solved spots uses heuristic presets and does not compute the full reraise tree or exact fold rates.

## CFR solving scope

Implementation: `scripts/poker/river_cfr.gd`, written for this project; no external AGPL solver is used.

It runs only when all of the following hold:

1. The river has been reached and only two players have not folded; the table may originally have had more seats.
2. It is the player's turn; facing a bet, the player can call in full with no equity difference caused by a short-stack call. When not facing a bet, both players still have chips and betting is allowed.
3. The difference in the two players' cumulative contributions equals the amount to call this street, and other seats have no excess contribution; side pots are not solved.

The public range removes community cards but **cannot remove the player's actual hole cards**. Otherwise the solved opponent strategy would secretly know what the player holds. Both sides rebuild priors from public history, sample 64 stratified representatives from their ranges ordered by hand strength, exclude collisions between the two sides, and form a joint probability and showdown payoff matrix. The current hand maps to its strength bucket only when querying the final strategy.

The abstraction uses 8 board-relative hand-strength buckets. Specific blocking differences within a bucket are merged; range sampling and bucket error are not part of CFR convergence error. If the current bucket has no sample coverage, no frequencies are provided.

The 1.9 action tree supports check, half-pot, and full-pot bets, and facing a bet: fold, call, min or pot-sized reraise. Each river branch has at most one bet plus one reraise, counting aggressions already made toward the limit; facing a reraise already made, only fold / call are compared. Sizes are clamped to the minimum legal raise and effective stack cap and deduplicated; reraising an opponent who is already all-in is forbidden. If the opponent has checked, the player checking ends in showdown; if the player acts first, the opponent still gets a chance to bet after a check. Both strategies are shared within their own information sets and do not act separately based on the opponent's real hole cards.

When facing an existing bet, the current pot's half is the zero-sum center, and terminal payoffs are mapped back to chip net value at the current decision. Thus fold EV is 0, and call EV is model equity × final pot minus call cost. New contributions inside the tree are recorded per actual actor, avoiding counting the opponent's existing bet as the player's loss. Hand-strength computation during range preparation runs in batches, and the solver version is part of the cache key.


Each CFR iteration freezes the strategy, traverses all abstract joint hand types, and accumulates counterfactual regret and the average strategy. Default is 1200 iterations. After solving, best responses for both sides are computed against the average strategy: within each of a side's information sets, first take the weighted sum over unseen opponent types, then choose an action, avoiding a "best response that knows the opponent's hole cards".

The interface shows `ε = (BR₀ + BR₁) / 2`, with units switchable between chips/BB. The target is 1% of the current pot. Only when ε reaches this **in-model** target does the highest-frequency action become the primary reference; otherwise the primary reference keeps heuristic advice and the frequency is marked as not reaching the target. Equilibrium is a mixed strategy, not always choosing the highest-frequency action.

The action table shows both frequency and model EV. That EV is expected over the joint opponent distribution at the current hand-strength bucket, with both sides following the average strategy afterwards; it is net value relative to the current decision point, with earlier contributions treated as sunk cost. It is not the exact EV of specific two hole cards, and may differ from separately computed real-hole-card range equity. Recursive EV computation is also checked against an independent Kuhn payoff formula.

Low ε only shows that the average strategy of this small game is close to equilibrium; it does not show that the full betting tree or real Texas Hold'em is similarly hard to exploit. Exact combos, more bet sizes and multiple reraises, and even continuous solving for the flop/turn are not done yet.

Algorithm references: [the CFR paper](https://poker.cs.ualberta.ca/publications/NIPS07-cfr.pdf) explains counterfactual regret minimization in two-player zero-sum imperfect-information games; [the Monte Carlo CFR paper](https://poker.cs.ualberta.ca/publications/NIPS12.pdf) discusses large action spaces and exploitability. The current implementation uses full-traversal CFR over a finite abstraction, without applying two-player zero-sum guarantees to multi-player spots. [CMU's introduction to its Pluribus research](https://www.cs.cmu.edu/news/2019/carnegie-mellon-and-facebook-ai-beats-professionals-six-player-poker) also shows that strong multi-player systems need separate, complex research and validation.

## Teaching and UX

- Settings adds a "Teaching" page: in-game teaching and review teaching have separate switches, persist independently, and cancelling a draft does not apply.
- The Teaching page can turn off the current mode immediately, stopping work and hiding cached advice right away; the other mode stays unchanged. With review teaching off, you can still play, jump streets, and see settlements.
- In a hand, information is revealed on demand through "Coach". When off, it shows "Teaching off"; tapping goes straight to Teaching settings, with no unexplained disabled entry.
- In review, judge first yourself, then tap Analyze; it shows how the actual action relates to the current reference, without grading by win or loss. Later actual actions are used only for result text, never in algorithm input or cache.
- 1.9 shows reference frequencies, model EV, and the gap to the highest value in the table for converged in-tree actions; choices with at least 5% frequency are marked "Matches mixed strategy", and low frequency does not mean definitely wrong. Uncovered sizes, unsupported spots, and results that miss the solving target are not given exact loss scores. When the call/fold gap is within estimation error or a small threshold, the "Close decision" note is kept.
- In-hand explanations add specific prices, break-even share, conditional thresholds for pure bluffs, or multi-player range reminders; BB / chip switching covers actions, model EV, and comparison results. Algorithm scope goes in secondary notes; the main area is for concrete actions and reasons.
- The teaching page directly shows the current hole cards and community cards. Advice, a short reason, and equity come first, followed by CFR support range/frequencies; the 169-class range grid expands on demand, with opponent switching.
- The review analysis page can jump directly to your next decision. Computation runs in frames, shows stage and progress, and can be cancelled at any time; changing steps cancels the old job.
- Portrait remains unified; the bet preset touch target grows from 40 to 56 logical pixels. All presets still only fill the amount; submission is confirmed by a separate button.

## Local teaching

Rules, ranges, equity, and river CFR are all computed on-device; the coach gives advice based on currently visible information. All lessons, training, and reviews work offline.

## Verification and open items

Automated tests cover combo blocking, normalization, reraise range tightening, cache changes with public actions, hidden/future cards not affecting results, joint rejection sampling with an analytic distribution, CFR legal frequencies, action positions / check terminal, spot rejection, and isolation and persistence of the two teaching switches.

The solver is also checked with standard Kuhn Poker: game value after 4000 iterations is about -0.055475 vs the theoretical -1/18 ≈ -0.055556; exploitability is about 0.003724. Independently enumerating both players' 64 pure information-set strategies gives exploitability that matches the solver's best-response algorithm. This test validates the algorithm and information-set implementation, not the predictive accuracy of real poker ranges.

1.9 adds 355 river-extension checks, of which 54 in-tree terminal paths are played action by action and settled through the real rules engine, comparing action legality, order, and payoffs. Coverage includes acting first, being checked to, facing a bet, after a reraise, different stack depths, opponent all-in, and rejection of short-stack call side pots; independent call formula and fold zero-payoff checks pass.

Still needed: empirical likelihood calibration, fixed-spot comparison with an independent professional solver, abstraction granularity error study, and latency/frame-time and temperature tests on low-performance Android devices. The user asked to defer device acceptance, so this round does only desktop automated tests, actual portrait rendering, and APK static checks.


## 1.4.0 Coach and computer difficulty

The table coach uses the same Advisor whitelist input and shows your current hole cards, action advice, and key reasons in an overlay; it does not open a full-screen analysis page or act for the player. You can turn the avatar off, choose left/right position, automatic or manual prompts, and brief or detailed reasons; review teaching still has its own switch. A new decision immediately clears the previous decision's analysis, and switching to the background or opening another page cancels the job. Full ranges and CFR details remain in the on-demand detailed analysis page.

Computer difficulty is independent of action interval: Beginner uses 32 uniform simulations, larger estimation noise, and looser calls; Standard keeps 96 range-weighted simulations; Advanced uses 256 range-weighted simulations and less action noise. All three levels access only this seat's known information and remain heuristic mixed strategies. Difficulty differences are a design choice; win-rate tiers have not been validated by long-term play or professional strategy benchmarks, and Advanced is not claimed to be GTO.


## 1.5: Why we do not promise full multi-player GTO

Full ranges, all stack depths, arbitrary legal bets, and the continuation tree for 2–6 players are far larger in computation and verification than the current on-phone real-time budget. The equilibrium convergence guarantee of two-player zero-sum CFR does not directly transfer to multi-player tables; a strategy that performs stably inside an abstract model does not mean the real full game has been solved.

In 2019 Pluribus outperformed top human opponents in six-player No-Limit Texas Hold'em, but the authors state its multi-player algorithm has no Nash equilibrium convergence guarantee and uses action and information abstractions. Here one must distinguish practical strength, in-model approximate equilibrium, and full-game solving. [Brown and Sandholm's original paper](https://noambrown.github.io/papers/19-Science-Superhuman.pdf).

A future path could be precomputed limited strategy packages on computer; they still must state stack depth, player count, action tree, ranges, and error. The current 1.5 replay and reports do not claim exact action EV, professionally labeled answers, or full multi-player GTO.

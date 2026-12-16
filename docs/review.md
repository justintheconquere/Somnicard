# 1.3 update notes

The current version uses posterior ranges from public actions, including the play/review teaching toggle, expandable range grids and limited river CFR. For algorithms, ranges, limitations and LLM decisions, [strategy.md](strategy.md) is the source of truth. Below is the 1.0 initial implementation record; the random-range description applies only to the old version.

# Review, equity and action advice

## Rebuilding a hand from its record

A complete hand record saves the starting stacks, blinds, dealer, starting deck, all public events and the settlement. `history.gd` first checks the JSON structure, number ranges and deck uniqueness, then creates an independent rules engine and re-executes every action. Rebuilt events and settlement must match the record, otherwise an error is shown. A failed read never modifies the original file or the current table.

During replay, the engine's event observer captures deal, blind, action, street change, refund and settlement snapshots. A separate decision snapshot is saved before each action, so analysis always uses the state before the action happened. The three streets dealt after an all-in also each have their own step instead of jumping straight to settlement.

Event snapshots may sit in the middle of a rules transition, so they offer no action buttons; only complete decision snapshots offer legal actions. The UI receives only a public deep copy from `view_for(0)`. All opponent hole cards stay hidden until the actual showdown, and folded players' hole cards are never revealed.

## Known-information boundary

`advisor.gd` uses a field allowlist and copies only your two cards, the current community cards, non-folded status, public stacks, pot, current bets and legal actions. It never receives the saved deck, burn cards, opponent hole cards, future events or settlement. Cache keys and random seeds also come only from these fields.

Tests deliberately change hidden hole cards, future events and the final result in a snapshot and verify that the estimates stay exactly the same. A snapshot that is already settled with revealed hole cards cannot be analyzed directly; you must go back to the earlier decision point.

The first version does not fit opponent ranges from betting history; public bets affect only the call cost, contribution layers and the number of opponents still contesting the pot. The random range is an explicit baseline assumption and should not be mistaken for real opponents holding any two cards with equal probability.

## How equity is computed

Each simulation samples without replacement from unseen cards, completes the board and draws two cards for each non-folded opponent. Unknown folds and burns do not need to be read; they are marginalized in the random unknown-card baseline model. 1600 simulations run in frame-sized batches with a per-frame budget of about 4.5 ms; switching step cancels at any time.

`fast_rank.gd` scores five to seven cards directly from rank counts and flush/straight detection; rule settlement still uses the original, independent brute-force best-five implementation. Tests cross-validate the two algorithms on 4500 random card sets plus targeted hand types.

- Win probability: the share of runs where your hand strictly beats every non-folded opponent.
- Tie probability: the share where you share the best hand with at least one opponent.
- Equity: a win counts 1, tying for best with n players counts 1/n, then average.

For example, with nine players sharing a royal-flush board, win probability is 0, tie probability is 100% and equity is 1/9. The sampling error shown in the UI is a conservative normal approximation derived from a bounded sample-variance upper bound, about ±2.5 percentage points; it does not cover model bias from a wrong opponent-range assumption.

## Pot odds and side pots

First add your call to the contribution, then split into layers by contributed amount. Folded players' chips stay in the pot but do not compete for the win; side pots above your contribution cap are not part of the contestable pot. Each simulation computes separately how many chips you get back from each layer.

Pot odds threshold = call cost / contestable pot including the call. The contestable-pot share is simulated equity weighted by each layer's amount; with short stacks all-in it can differ from equity against all opponents as a whole.

Example: you have only 20 chips in total and have put in 10; two opponents have each put in 100. After calling 10 more, the contestable main pot is 60; the other 160 is the opponents' side pot. The threshold is 10/60, not 10/220.

Call model net value = simulated average chips returned − call cost. Chips already invested are sunk cost; this assumes no further betting, so it excludes future call pressure, implied odds, rake or integer split odd chips, and is therefore not a real profit prediction for the whole hand. For pot odds concepts see the [PokerStars official lesson](https://www.pokerstars.com/poker/learn/lesson/pot-odds/).

## Scope of advice

When negative call net value clearly exceeds simulation error, lean toward folding; near the threshold, state the uncertainty explicitly; when a free continue is possible with no clear edge, suggest checking. When equity is significantly high and raising is allowed, offer teaching sizes of 3 BB or half pot, clamped to the legal range.

This is not a strategy solver: it does not compare the optimal expected value of all bet sizes and does not model fold rates, range updates or later play. Do not judge decisions by final win/loss alone. Future LLM features should explain these structured metrics and must not take over hand ranking or settlement.

## Save and restore

Full records use schema_version 1 and stay compatible with older formats; newly added metadata such as timestamps does not affect replay. Write to a temp file, flush, close and then rename to avoid leaving half a JSON during a normal write. Corrupt files report an error on their own; other hands can still be read.

After each change to hand state, also save `user://session.json`. Restoring goes through the same rules rebuild and event validation, keeps hole cards, the remaining deck order, current actor, legal actions, stacks, dealer and hand number, and starts paused. The computer's random decision state is reinitialized, so later choices may differ; existing records and future deal order do not change. There is only one current table save; starting a new table replaces it.

## BB and chips

Rules, saves and caches always use integer chips. The display layer converts units uniformly; switching units does not resample and does not change bet amounts or computed advice. Before switching the unit, the input field commits text edited in the old unit, to prevent reading 2.5 BB as 2.5 chips.

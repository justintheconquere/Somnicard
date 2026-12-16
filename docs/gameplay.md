# Understanding the code from the first hand

## How a hand plays out

`start_hand()` first sets the dealer and blind positions, shuffles the deck, then deals two rounds of hole cards one by one around the table. In a heads-up game the dealer is also the small blind and acts first preflop; after the flop the big blind acts first. Each street burns one card before dealing community cards.

`act()` takes a seat, an action, and a total raise amount, first checks that it is that player's turn and that the action is valid, then deducts chips. The next street starts only after every player who can still act has responded; the end of a betting round cannot be judged by "contributions are equal" alone, or the big blind's chance to raise would be missed.

The four betting rounds are preflop, flop (three cards), turn (one card), and river (one card). When only one player has not folded, the hand settles immediately; when at least two players remain at the end of the river, there is a showdown. After an all-in, if no new bet can be contested, the remaining community cards are dealt automatically.

## Why the three chip amounts are kept separate

Each seat keeps `stack` (remaining chips), `street_bet` (chips put in on this street), and `total_bet` (chips put in during the whole hand).

For example, if the small blind has already put in 5, clicking "Raise to 30" deducts 25 more. After the flop `street_bet` resets to zero, while the whole-hand contribution stays in `total_bet` for the final pot split. After every legal action, all remaining stacks on the table plus the pot should equal the total chips at the start.

## Minimum raise and short-stack all-in

With blinds of 5/10, the first minimum raise is to 20. If someone raises to 30, the raise increment is 20, so the next minimum raise is to 50, not mechanically doubling to 60.

When a player has too few chips for the minimum increment they can go all-in, but an incomplete raise does not automatically reopen raising for players who have already acted. When several short-stack all-ins happen in a row at a multi-player table, the program uses the cumulative increase since that player's last action to decide whether raising reopens.

## Main pot, side pots, and ties

Suppose three players go all-in for 50, 100, and 200. The part of the last player's bet above 100 is uncalled and returns 100. The main pot is 50 × 3 = 150, contested by all three; the side pot is 50 × 2 = 100, contested only by the last two.

Chips put in by players who fold stay in the pot, but those players lose eligibility to win. The program merges contribution layers with identical contenders, so folded chips are not mistakenly split into multiple pots. Ties split each actual pot separately, and leftover whole chips are awarded to tied players in seat order starting to the left of the dealer.

`evaluator.gd` enumerates all 21 five-card combinations from seven cards and compares hand type and kickers. A2345 counts as a 5-high straight; all five community cards may be used; suits never break ties.

Betting, heads-up action order, and pot splitting follow the official [Poker TDA rules](https://www.pokertda.com/view-poker-tda-rules/). This project is an offline practice table with automatic dealing; it does not simulate misdeals, floor rulings, table changes, or full tournament blind management from live events.

## Why the computer cannot see your cards

The computer only receives a deep copy produced by `view_for(own seat)`: its own hole cards, the community cards, public chips and actions, and the set of legal actions. That view has no future deck, burn cards, or opponent hole cards, and modifying it cannot change the real game state.

Computer strategy makes rough decisions based on the starting hand or made hand type and the calling pressure, with a little randomness. It is not a solver. The 1.0 "Advice" entry separately provides win-rate estimation against random ranges and heuristic action advice, and rule explanations stay under "More → Hand action log"; neither claims to be an optimal strategy.

## Records and review

Every action is saved as an event. After a complete hand ends, JSON is written to `user://hands`, containing starting stacks, blinds, dealer, starting deck, events, and settlement. Tests read the JSON back from disk, replay the actions in order, and compare the settlement result.

JSON parses numbers as floats, so the loading boundary must convert card IDs, seats, and amounts back to integers. Current tests cover this process. The complete deck is only for post-hand records and is not exposed through the computer's information interface.

The 1.0 review screen can replay step by step from the start, or jump by street or to your own decision points. Advice is regenerated from the information whitelist at that moment; it cannot use cards dealt later or the final result. For details see [Review and advice design](review.md).

## 2–6 player table setup and layout

From 2.2.0 each table seats at most 6 players (`Table.MAX_SEATS`); solvers, opening charts, evaluation, and layout all target 2–6 players only. This is a breaking change: in-progress 7–9 player tables from older versions cannot be restored, and 7–9 player history is no longer read. The rules layer uses a seat array, and the action loop skips folded, all-in, and empty seats; tests cover random rules simulations for 2–6 players and consecutive hands against 2, 4, and 6 computer players.

The new table page lists 2–6 players side by side, all including you. You can choose 15, 50, 100, or 200 BB starting stacks for each player; 15 BB is for practicing short-stack push-or-fold. After a restart the previous table can be restored, and existing complete history is not affected by starting a new table.

You are fixed at the bottom, and the other seats are arranged in order around the table. A gold border marks the actor, a green border marks the winner, and folded or eliminated seats are dimmed. Hole cards are revealed only at showdown; hearts and diamonds use light red, spades and clubs use light color. Compact seats use T for 10. Wider viewports automatically enlarge seat text and panels.

Clicking "Change table" in the game pauses the computer timer; changing the player count does not immediately affect the current table. Click "Return to table" to continue the current hand; only clicking "Reset chips and start a N-handed table" creates a new table. The replaced incomplete hand is not saved as a complete record. Completed history records are kept.

Each computer has its own random state, rotates through balanced, steady, and positive tendencies, and its strategy considers the current number of players who have not folded, but it is still a simple rule-based strategy.

The current multi-player consecutive-hand practice uses simplified rules that move the dealer and skip empty seats; when shrinking to heads-up, the previous hand's big blind is prevented from posting the big blind twice in a row. A multi-player tournament would need separate dead-button, elimination transition, and blind-increase rules; the current version should not be claimed to be a full tournament manager.

## Betting shortcuts

- "Chips / BB" at the bottom of the "More" menu switches the display unit for the whole table, records, and input; actual chips are still stored as integers. Blinds are fixed at 5/10, so 2.5 BB = 25 chips. Switching does not change an already selected amount.
- The raise button on the table directly shows the minimum raise-to amount; tapping it opens the bet panel. When it is your turn, the action area above first states the action you are responding to (for example, "Xiaoxia raised to 3 BB, your turn").
- Preflop "Min", 2.5 / 3 / 4 BB, postflop ⅓ / ½ / ⅔ pot, full pot, and −1 BB / +1 BB with the slider only select an amount; you still need to tap the Bet/Raise button afterwards. Postflop, the approximate share of the pot is shown below the amount.
- Pot fractions compute the raise increment based on the pot after calling. For example, with a pot of 100, a current bet of 20, and 20 to call, a half-pot raise is to 20 + (100 + 20) × 0.5 = 80.
- All presets are clamped to the legal range; values below the minimum raise are raised to the minimum, and values above the stack are capped at all-in. The interface shows both the total for this street and the chips still to put in. Shortcut buttons are also disabled when raising has not reopened.
- The minimum chip on this table is 1, and BB input can be precise to 0.1 BB. The system syncs the SpinBox value and display text to avoid reading back a stale amount when switching units quickly.

You can pause the hand, choose slow/standard/fast computer pace, or turn on "Fast-forward after fold". The next hand always starts when you tap, so you can look at the settlement first. When you are out of chips or only one player at the table has chips left, you can use "Rebuy and restart table" at the selected starting depth.

1.1 moves speed, fold fast-forward, and display preferences into "Settings". Edit a draft first; the table updates only after tapping "Apply settings". Cancel or Back discards changes. An amount just typed in the input box is kept before switching units. Preferences are saved with a temp file plus rename, and old settings automatically get defaults for new options.

All-in protection is on by default and covers three entry points: the all-in button, calling with your whole stack, and raising to your whole stack. The confirmation page shows the extra contribution and this street's total; Cancel leaves the hand unchanged. Restarting the table always asks for confirmation, and cancelling a table change also cancels temporary player count / stack depth. Keyboard shortcuts and computer timers are uniformly blocked while the topmost page is open.

Both phone and computer use portrait orientation; view explanations and records under "More → Hand action log". Desktop shortcuts are F fold, Space check/call, R focus amount, P pause; typing in the amount input box does not trigger them.

Table type, stack depth, display unit, and computer speed are saved in `user://preferences.cfg` and reused on the next launch. You can adjust them at any time in the table setup panel.

## Tests

Run `tools/check.ps1`: resource import, rules cases and 270-hand simulation, original UI integration, 2–6 player table setup and computer play integration, and a full-hand launch check. The multi-player UI test runs 24 hands and checks that seats do not overlap, do not cover community cards, chip conservation, BB/chip conversion, pot shortcut buttons, pause, cancelling a table change, and real computer timers. Tests also cover JSON saving and replay.

Screenshot tool arguments: `-- --capture-test --players=9 --capture-state=flop`, or `--capture-state=complete`. `--lobby` captures the table setup page; phone and computer use the same portrait layout by default. Output goes to `.local/`; combine with Godot's `--resolution 1600x720` to check the centered portrait area in a wide window. Android device tests still need a connected and authorized device.


## 1.2 Phone portrait

Android is portrait by default. The bottom "Raise" button first opens a panel; choose BB / chips and a bet preset, then tap Raise or All-in to act. Collapsing and Back never submit.

"More" contains Settings, Change table, History, and Action log; on multi-player tables you can tap a seat to see details. Complete hand history is shown as cards in portrait; tap one to review it. The review table and analysis are two tabs that keep the current step. On computer you can try it with `tools/run.ps1`. Device acceptance is deferred.


## 1.2.1 Unified orientation

Only portrait interaction is maintained. On computer the default is 450×850 with no launch arguments; a larger window keeps the centered portrait game area. All overlays, settings, and reviews live in that area; resizing the window does not close the raise panel, submit an amount, or reset the hand or review step. The orientation toggle button and the landscape-only sidebar toggle have been removed.

## Per-opponent setup (1.6.0)

From the table setup page open "Opponents / Settings", tap a computer seat first, then choose "Decision skill" and "Action style" separately. Seats set to "Follow default difficulty" change with the in-game default difficulty; seats assigned Beginner, Standard, or Advanced stay independent. The three styles are Balanced, Passive-leaning, and Aggressive-leaning; aggressive does not mean stronger. Multi-player tables can mix configurations, and individually assigned seats are kept after changing the player count.

During a hand, tap a computer seat → Configure this opponent; you can also enter from More → Settings → Opponents. Changes take effect from the next computer decision; Cancel discards the draft. Hand history records configuration change points; replaying from a historical decision uses the configuration at that time. The current table and training progress save configs, and restoring the default-difficulty inheritance relationship is not lost. Old history without config metadata uses the current settings.

"View measured strength and scope" contains the fixed evaluation results for this version. BB/100 is the average big blinds won per 100 hands; when the 95% interval crosses 0, the comparison cannot be judged to have a stable edge. These data come only from the stated computer lineups and do not represent win rates against real players.

## Training Room (2.1.2)

The Training Room has three parts: `scripts/ui/training.gd` only handles the frame and back navigation; `training_hub.gd` is the home page (start button, mastery for the four topics, set summary, practice records); `training_case.gd` handles the single-question flow (answer → analysis → result card → next question, or finish the hand with your own choice).

Question selection, grading, and review are all pure functions in `scripts/poker/training_store.gd`, derived only from existing answer records without adding storage fields:

- `grade()`: groups coach comparison results into good choices (Matches advice, Matches mixed strategy), acceptable (Close decision, low-frequency choice, different size), and deviations from advice (Different choice); bet sizes outside the solved range are left unscored.
- `review_due()`: spots where you deviated appear again in later practice; they leave the review queue only after two consecutive non-deviating answers on different dates.
- `pick()`: each set places up to two due review questions first, then unseen spots (your own hands before built-in spots, low-mastery topics first), and fills the rest with the spots not practiced for the longest time. When a topic is passed, it selects only within that topic.
- `topic_name()`: maps the old names "Raise sizing, Call hesitation, Bluff judgment" to the four current topics.

Finishing the hand always uses `Practice`'s sampled mode to re-deal unknown cards; the result is stored separately as a branch and does not enter real hand history. Tests are in `tests/training_test.gd`.

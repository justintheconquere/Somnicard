"""Build the shipped evidence text and full report from frozen evaluations.

Run from project root after opponents.gd with the documented seeds/flags.
No strategy changes or selective filtering of unfavorable results.
"""
import hashlib
import json
from pathlib import Path
from statistics import mean, stdev

root = Path(__file__).resolve().parents[2]
strength = json.loads((root / '.local/opponents-holdout.json').read_text(encoding='utf-8'))
styles = json.loads((root / '.local/opponents-styles.json').read_text(encoding='utf-8'))
assert strength['blocks'] == 1024 and strength['seed'] == 760001 and strength['games'] == 18432
assert styles['blocks'] == 128 and styles['seed'] == 97000001 and styles['games'] == 1152
out = root / 'docs/benchmarks'
out.mkdir(exist_ok=True)
strength['source_sha256'] = {name: hashlib.sha256((root / name).read_bytes()).hexdigest() for name in [
    'scripts/poker/local_bot.gd', 'scripts/poker/range_model.gd',
    'tools/benchmarks/legacy_bot.gd', 'tools/benchmarks/opponents.gd']}
strength['paired_comparisons'] = {}
for count in (6, 9):
    a = strength['block_bb_per_100'][f'{count}max-L2']
    b = strength['block_bb_per_100'][f'{count}max-L1']
    differences = [x-y for x, y in zip(a, b)]
    avg = mean(differences)
    half = 1.98 * stdev(differences) / len(differences)**0.5
    strength['paired_comparisons'][f'{count}max-advanced-minus-standard'] = {
        'difference_bb_per_100': avg, 'ci95_low': avg-half, 'ci95_high': avg+half}
(out / 'opponents-1.6.0.json').write_text(json.dumps(strength, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
(out / 'styles-1.6.0.json').write_text(json.dumps(styles, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')

def result(key):
    s = strength['summaries'][key]
    return f"{s['bb_per_100']:+.1f} [{s['ci95_low']:+.1f}, {s['ci95_high']:+.1f}]"

labels = ['Beginner', 'Standard', 'Advanced (experimental)', 'Legacy Standard']
intro = '''# Computer Opponent Design and Measurements (1.6.0)

The three levels represent different decision logic. Current data supports that Beginner is weaker than Standard / Advanced; Advanced has not yet been shown to be consistently stronger than Standard, so it is marked as experimental. There is no human comparison data, so these results cannot be converted into human ranks, cash-game stakes, Elo, or professional skill levels; the win rates also cannot be extrapolated to real games.

## Logic of the three levels

| Level | Preflop | Postflop | Deliberate limits |
| --- | --- | --- | --- |
| Beginner | Wide entry, weak position effect, fewer voluntary raises | 24 uniform range simulations, noisy estimates, loose calls, coarse hand-strength betting | Models the loose calling and limited position awareness common in casual players; not random button-pressing |
| Standard | Tightens range by position, call price, and number of raises; raises actively with strong hands | 72 public-action range-weighted simulations, accounting for position realization, draws, and multiway pots, with explicit value / draw betting rules | Only local heuristic decisions; does not search future streets |
| Advanced (experimental) | Applies position and price thresholds more consistently; short-stack adjustments, a few suited-ace reraises | 160 weighted simulations; compares one-street response approximations at 1/3, 2/3, and pot sizing; caps value-bet, semi-bluff, and pure-bluff frequencies separately | Response model not calibrated on human data and does not search reraises or later streets; complex side pots fall back to heuristic strategy |

All levels see only their own hole cards, the current community cards, public actions, stacks, and legal actions. With the same known information, changing other players' actual hole cards does not change the output. When the effective sample is too small, samples shrink toward a uniform range; more samples do not mean a stronger opponent. Only draws where private cards actually participate are used for the actor's own semi-bluff decisions.

Advanced raise EV uses an assumed call probability, caller hand strength, and expected commitment, with an uncertainty discount. Correlations among call probability, future equity realization, and expected commitment are approximations; even for one street this is not an exact optimal solution. It cannot be used to claim full GTO or exploitability guarantees. Teaching uses separate advisor / CFR modules and is not replaced by the computer strategy.

## Action style and per-seat settings

Passive-leaning / Balanced / Aggressive-leaning are independent of difficulty: they mainly control VPIP, raising, marginal pressure, and bluff frequency. Aggressive does not automatically get stronger hands, and passive-leaning does not mean low difficulty. It does not directly raise all call probabilities by style.

On the new-table screen under "Opponents / Settings", or during a game by tapping a computer seat -> Configure this opponent. Computer seats 1-8 can each be set separately; seats following the default update with the global difficulty, while independently set seats are not affected. Changes take effect from the next computer action; Cancel and Back discard the draft; changing the player count keeps configurations that are temporarily unused. Saved games keep the inheritance relationship, and history stores the event boundary of each configuration change; review display and training replays use the configuration at that moment and do not read later changes. Training on old records without metadata uses the current configuration.

## Frozen evaluation design

- 100 BB effective starting stacks, blinds 5/10, no ante, no rake, stacks reset every hand; does not include tournament ICM, persistent table profiles, or eliminations.
- All heads-up pairings among the three levels, plus each level against the frozen 1.5.0 Standard computer. Each independent deal order swaps seats for both players, and the two results form one block. Each HU pairing plays 2,048 hands.
- 6-handed tables use two of each level and 9-handed tables use three of each level, all Balanced style. Each deal order rotates the three levels so each level covers every position; 3,072 hands per table type.
- 1,024 independent deal-order blocks in total, 18,432 hands, fixed seed 760001. Development tuning used only 16 / 512 blocks with seed 11111, which corrected an overly high pure-bluff frequency; the strategy was not adjusted further based on the final test results.
- A separate 128-block nine-player mixed-style test with seed 97000001 uses one of each difficulty × style and rotates nine times, for 1,152 hands total. It describes style behavior and does not rank styles by strength.
- Intervals are approximate Student t 95% intervals computed over independent deal-order blocks, keeping the correlation of rotations within the same deal order. Multiple comparisons are descriptive and are not corrected for multiple testing. Net results are in BB/100, positive means profit. Behavior stats use player hands, including hands where a player only paid blinds; VPIP is a preflop voluntary call / raise, PFR is a preflop raise.
- Poker winnings have very high variance; a few wins and losses cannot measure skill. See the [AIVAT original paper](https://poker.cs.ualberta.ca/publications/aaai18-burch-aivat.pdf). This project uses paired rotation and block-level intervals and **does not implement AIVAT**.

## Full heads-up results

| Comparison (former is the return) | BB/100 [95% interval] |
| --- | --- |
'''
rows = [('Standard vs Beginner', 'HU-0-1-L1'), ('Advanced vs Beginner', 'HU-0-2-L2'), ('Advanced vs Standard', 'HU-1-2-L2'),
        ('Beginner vs Legacy Standard', 'HU-0-3-L0'), ('Standard vs Legacy Standard', 'HU-1-3-L1'), ('Advanced vs Legacy Standard', 'HU-2-3-L2')]
text = intro + ''.join(f'| {label} | {result(key)} |\n' for label, key in rows)
text += '\nStandard and Advanced both have positive evidence against Beginner; the interval for Advanced against Standard crosses 0. The intervals for new Standard / Advanced against Legacy Standard also cross 0, so we cannot claim the new decisions reliably earn more than the old version.\n\n## Multiway mixed tables\n\n| Table type | Level | BB/100 [95% interval] | VPIP | PFR |\n| --- | --- | --- | --- | --- |\n'
for count in (6, 9):
    for level in range(3):
        key = f'{count}max-L{level}'
        b = strength['behavior'][key]
        text += f"| {count}-handed | {labels[level]} | {result(key)} | {b['vpip_pct']:.1f}% | {b['pfr_pct']:.1f}% |\n"
text += '\nSame-block paired "Advanced minus Standard" differences:\n\n'
for key, s in strength['paired_comparisons'].items():
    text += f"- {key[0]}-handed: {s['difference_bb_per_100']:+.1f}, 95% interval [{s['ci95_low']:+.1f}, {s['ci95_high']:+.1f}] BB/100.\n"
text += '\nBoth levels can profit from Beginner opponents\' leaks, but that does not mean the same win rates against real players; the mean ranking is also inconsistent across table types.\n\n## Style measurements (nine configurations at one table)\n\n| Level | Style | Player hands | VPIP | PFR | Postflop aggression* |\n| --- | --- | --- | --- | --- | --- |\n'
for level in range(3):
    for style in (1, 0, 2):
        b = styles['behavior'][f'9styles-L{level*3+style}']
        text += f"| {labels[level]} | {['Balanced','Passive-leaning','Aggressive-leaning'][style]} | {b['hands']} | {b['vpip_pct']:.1f}% | {b['pfr_pct']:.1f}% | {b['postflop_aggression_pct']:.1f}% |\n"
text += '''
*Postflop aggression = (bets + raises) / (bets + raises + calls); excludes checks and folds and is not a share of all actions. Real spots vary with opponent actions, so whole-session statistics cannot be treated as a strict same-spot causal effect. A separate matched-decision test uses the same KQo opening, 400 shared random seeds × three levels × three styles, and verifies for all three levels that the raising frequency is Passive-leaning < Balanced < Aggressive-leaning.

## Reproduce and next steps

```powershell
& $GodotExe --headless --path . --script tools/benchmarks/opponents.gd -- --blocks=1024 --seed=760001 --out=res://.local/opponents-holdout.json
& $GodotExe --headless --path . --script tools/benchmarks/opponents.gd -- --styles --blocks=128 --seed=97000001 --out=res://.local/opponents-styles.json
python tools/benchmarks/report.py
```

`$GodotExe` is the local Godot 4.7.2 console path. Raw block results and code digests are saved in [strength results](benchmarks/opponents-1.6.0.json) and [style results](benchmarks/styles-1.6.0.json). Fixed strategy, the same Godot version, seed, and machine architecture reproduce the experiment; runtime is not guaranteed to be identical.

Automated tests cover 2-9 players, unequal stacks, short-stack all-ins, legal betting, chip conservation, hidden-information isolation, private-card draws, settings drafts, inheritance / restore, historical configuration time boundaries, and training. Desktop action timing is only a local performance observation and does not represent Android timing; real touch input and long-session performance still need device feedback.

Next steps need new frozen samples, 50 / 200 BB, more fixed baselines, and manually reviewed spots to further verify the difference between Standard and Advanced. Human-level calibration requires voluntarily provided game data or controlled human play, then comparing behavior and results by position, depth, and player count; such data is not available yet.
'''
# Historical 1.6 report: docs/opponents.md and the in-game text are now maintained by hand.
(root / '.local/opponents-1.6.0-report.md').write_text(text, encoding='utf-8')
print('Generated the historical 1.6 report under .local/.')

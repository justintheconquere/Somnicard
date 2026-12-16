# Version History

The content below keeps historical version notes and does not represent the current release state.

## 2.2.0 (2026-11-04)

- Up to 6 players per table (breaking change): a new table only allows 2–6 players; in-progress 7–9 player tables from older versions cannot be restored, and 7–9 player history records are no longer read. Save and backup formats are unchanged.
- Computer opponent opponent-4: same-deal comparison (heads-up 100 BB, 40,000 hands each) gives +16.1 [+9.6, +22.5] BB/100 against the old Advanced level, +41.8 [+33.2, +50.4] against Standard, and +143.1 [+131.0, +155.2] against Beginner; the measurements under Settings → Computer Opponents were re-run for 2 / 4 / 6-handed tables.
- Fixed Chinese punctuation immediately followed by English letters or digits (for example "2.5 BB, your turn to act") showing as boxes on Android: the UI now uses a bundled Noto Sans CJK SC subset font (about 0.7 MB, OFL 1.1).
- The help topic "How the coach's advice is calculated" now states the scope of the opening charts, short-stack charts and turn solver.
- Short-stack all-in equilibrium (≤15 BB): pre-solved all-in / call charts for 2–6 players; the coach and the Advanced computer use them directly in covered spots. Heads-up is a complete all-in game equilibrium; for 3–6 players it assumes at most one caller.
- New tables add a 15 BB starting stack for short-stack practice.
- Turn solving: with two players left on the turn, the coach computes an abstract turn + river equilibrium on the spot (vector-form CFR+); review can add compute time with "Deep turn analysis". When the target accuracy is not reached, the heuristic advice is used.
- New coach section "What the opponent may hold": postflop, it gives proportions for strong / medium / draw / air hands and the most common starting hands; ranges are widened against Beginner opponents, while against Advanced opponents the preflop reading follows the opening chart. Detailed mode shows the reading accuracy measured against the game's computer opponents.
- Review replay: when stepping forward or auto-playing, bet chips slide from the seat to the table, are swept into the pot on the next street, and fly to the winner at the end; new bets on the table get the same animation.
- Training result page: completion ratio at the top, one card per question, and a colored label for each verdict.
- Preflop 100 BB approximate equilibrium (70–140 BB): a simplified open / 3-bet / 4-bet / all-in game, always heads-up pots, with postflop value estimated from an equity-realization assumption. The coach and the Advanced computer use it in covered spots; the aggressive-leaning and passive-leaning styles adjust marginal hands from the chart basis.

## 2.1.3 (not released separately; content merged into 2.2.0)

- Table:
  - The "chips / BB" switch moved into the "More" menu, and the menu entries now have icons.
  - The raise button directly shows the minimum raise-to amount.
  - Bet panel: a large amount with − / +, a thicker slider, postflop shows the approximate share of the pot, and a ⅔ pot option is added; the small arrows on the number field are removed.
  - Coach panel: first the verdict and two key figures (pot share, break-even threshold or win rate), with "Full analysis" and "Coach settings" below.
  - Computer opponent seats get 8 round avatars and an action status label; the outline and glow are stronger for the player to act; the table adds edge vignette and an inner-ring highlight.
- Review history: each hand shows your two hole cards, table type, time and a colored win/loss; the hand number moved into "Tools"; the replay top bar keeps only list, tools and back; the analysis panel uses the coach panel style.
- Each of the seven help topics has its own icon.
- Button spec: four levels (primary, secondary, outline, text link), three heights, unified corner radius; solid buttons have a darker bottom edge and sink when pressed; back, collapse and cancel are now outline style; the table top bar becomes pause / continue and a "More" icon; fold, call, raise and all-in are recolored; the gold focus ring appears only after keyboard or gamepad input.
- New table: player count (2–9) and starting stack are side-by-side choices, with the avatars and difficulty of the opponents about to sit, and a summary of the opponent difficulty mix at the bottom.
- Opponent configuration: avatar list, character card (a one-line intro plus current difficulty and style), and difficulty and style are side-by-side choices; tapping a seat at the table also shows the character intro.
- History filters: 8 drop-downs become rows of tags in a "Filters" panel; selected conditions are shown below the search box and can be cleared in one tap.
- Home adds "Recent performance": net BB over the last 30 hands, VPIP rate, training mastery rate and practice streak.
- Table: at showdown seats show hand type and win/loss, and the five winning cards get a gold border; when it is your turn, the previous action is shown; community cards are larger heads-up and shrink for 7+ players according to the gap between the side seats.
- "Appearance & Sound" adds display size (Small / Standard / Large), scaling the whole interface.
- Settings: switches become sliders, and choices with two or three options are side-by-side.
- Motion: a slight shrink on button press, page fade-in, pot increase and a small winner-seat hop all follow "Table animations" and Battery Saver.

## 2.1.2

- Training Room rebuilt, following trainers such as GTO Wizard: the home screen has a single "Start Practice" button and mastery for the four topics; each 5-question set is picked automatically (first review spots where you went off advice, then new spots from the weakest topic, preferring your own hands).
- Before answering, a question shows only the situation description, the table and the controls; a raise first opens the amount and then confirms. After answering, it shows the three-level rating "Good choice / Acceptable / Off advice", the recommended action, the EV gap under the restricted model and the full reason. Spots that go off advice enter review automatically and leave it after two consecutive non-deviations on different days.
- Training Room and Learning Path share the same four topics: Preflop entry, Facing a bet, Taking initiative and River decisions; old record names such as "Raise sizing" are mapped to the new topics on load, and save and backup formats are unchanged.
- Removed the Training Room tab pages, topic and source drop-downs, replay mode choice, "Not understood yet" switch and statistics page; replaying the hand always redeals unknown cards. Real-hand statistics moved to the top of the review history page.
- The Advanced computer opponent drops the "Experimental" label; in-game measurements are re-measured for opponent-3.
- Unified UI spec (four text levels, color roles, three card types, entry rows with icons) applied to Home, Training Room, Settings, Learning Path and Help; 17 icons added. Rules in [UI Style](ui-style.md).
- Data visualization: Training Room topic mastery becomes progress bars; Home adds questions practiced, recent mastery rate and due-review count; the verdict card is split into verdict, key figures (pot share, call threshold, gap to the model optimum), why and detailed reason; the set summary, review history statistics and Learning Path progress become number cards.
- Help becomes expandable questions and answers under seven topics, with content rewritten as Q&A; removed the old long help text in the review page that had no entry left; each training topic adds a "What you practice" line; advice-accuracy notes are consolidated under "Help → Coach & Review", and other pages keep only one pointer; Learning Path and Home drop repeated progress text.
- First-run onboarding: a new install shows a three-page intro (what this is, where to start, how the coach works); it can be skipped and appears only once. Existing users with hands or settings do not see it.
- New illustrations: coach avatar (switches to a thinking pose while analyzing), card back, Home hero art, and empty-state illustrations for no hands, no practice records and set complete.

## 2.1.1

- Bet amount input opens the numeric keypad on phones (integer keypad for chips, with a decimal point for BB), on both the table and the Training Room.
- The Advanced computer opponent is upgraded to opponent-3: equity simulation 160 → 320 runs, and the heads-up Button opening range is wider; the same-deal comparison method and results are in [Computer Opponents](opponents.md).
- The Training Room is split into home and practice components, and bet amounts, table text and the portrait layout are split out of main.gd; features are unchanged.

## 2.1.0

- Offline: uses local computer opponents, coach and analysis; the online model service is removed and records are kept only on the device.
- New sleepy card logo, splash screen and Android icon.
- Settings organized into five categories: Table & Controls, Appearance & Sound, Coach & Teaching, Computer Opponents, Data & Backup.
- Added dealing, chip-to-pot and pot-award animations, with support for turning animations off and Battery Saver.
- Learning Path expanded to 12 lessons with 60 questions, adding mistake review and progress backup.
- The release build uses a dedicated signing key and the new package name `com.somnicard.game`; it can coexist with the trial build, with records migrated through backup.
- The download address moved to the official site `https://somnicard.nightricecake.com/`, with install packages at `/download/<file name>`; on 2026-10-31 the [GitHub v2.1.0 Release](https://github.com/mcxddd/Somnicard/releases/tag/v2.1.0) was published, and the source was made public as the user decided.

## 2.0.x

- 2.0.0 reorganizes Home and the Learning Path and adds the 8 lessons / 24 questions of that time, lesson progress and learning backup.
- 2.0.0 adds layered help, privacy and license notes, sound effects and vibration, battery settings, and fixes the Android background render pause timing.
- The 2.0.0 / 2.0.1 trial builds keep the original package name and signing key and support in-place upgrades that keep data; the release signing and the official-site product page were delayed.
- 2.0.1 fixes missing publicly observed facts for the AI, outdated lines and CommandCode DeepSeek parameter detection; completes regression, Android in-place upgrade and public download checks.

## Development notes before 2.0 (historical document)

# Somnicard

A Texas Hold'em practice game for Android. Supports local computers and configurable model opponents, with hand-by-hand review and offline teaching.

## Current version: 1.13.0 — touch model selection, opponent request log and seat bubbles

Phone browser download: Somnicard 1.13.0 APK (the old address is dead: `https://mygit.nightricecake.com/downloads/somnicard/somnicard-1.13.0-debug.apk`). For full features, measurement methods and limits, see the 1.11.0 notes; for release checks, see Server downloads.

1.13.0 fixes the model list not scrolling and adds truncated recovery with a retry limit; tap an AI seat to see this table's API requests, visible replies, elapsed time and usage; the content unlocks after the hand ends. Speech appears in a bubble next to the seat and review replays it in the original steps. For features and limits, see the 1.13.0 notes; for checks, see Android acceptance for this version.

1.12.0 adds default names and manual renaming for local opponents; table talk centers on the current action and filters small talk / template content. Android 14 and 16 emulator acceptance passed 441 checks each, and found and fixed Android Back exiting directly and settings input fields being covered by the soft keyboard. For features, see the 1.12.0 notes; for the check process and limits, see Android acceptance.

1.11.1 completes the full-game regression and fixes Training Room multiway bet occlusion. 19 test suites and the launch check pass, adding a 2,795-hand continuous rules stress test and cross-feature checks. For scope and physical-device / real-model limits, see Test records.

New multi-service / multi-model profiles with per-seat selection, optional system-encrypted key storage, AI explanation and Q&A enabled separately for play and review, key-decision review and same-topic new-spot practice. Offline river solving extends bet sizes, effective all-ins and fine analysis, with a compute budget and continued computation. Settings adds an independent hand-strength evaluation with local measurements on 21,312 hands; online models can be tested in batches, paused, resumed and exported. AI setup keeps automatic model discovery from the address and key, search, connection tests, and presets such as CommandCode / DeepSeek, so users do not need to choose JSON or low-level request formats. Coach figures come from local computation; the large model only adds explanations and is given information isolated to the current step. Advanced GTO remains limited to heads-up river abstractions, not a full multiplayer solve.
1.9 extends river CFR to facing bets and adds minimum / pot reraise; review and training show the action, reference frequency and model EV together, recognize mixed play and close choices within estimation error, and do not score uncovered sizes. Teaching adds hints on the current price and the purpose of a bet. AI services add DeepSeek, OpenAI, SiliconFlow and Alibaba Cloud Bailian presets; opponent names can be typed in or generated as candidates by a model, then chosen and saved. See the 1.9.0 notes.

Settings → AI Services & Sparring: enter a Chat Completions-compatible base URL, model and API key, test the connection and save; Settings → Computer Opponents: enable online AI per seat, choose a name, level and aggression, and mix with local computers. Ordinary identity memory is limited to the current table session and is kept across consecutive hands and table restore; saving as a long-term sparring partner keeps memory across tables. Model output passes rule checks; on failure, retry or let the local computer take over the hand. Speech uses a separate request with public information only. 1.11 can optionally remember the key with system encryption and enable the AI coach separately. Online model levels are targets; real service results must be measured on the evaluation page. See the 1.8.0 usage and technical notes.

A standalone home screen provides start / continue game, Training Room, hand review, Settings and Help. A new table only configures player count, stack and computers; Settings uses a category list and detail pages, and backup moved to "Data & Backup"; Training is split into start practice, practice records and performance statistics. Returning home keeps the current table; settings keep drafts across categories, and cancel does not apply them. For navigation structure and product references, see the 1.7.0 release notes.

1.6.2 fixes accidental selection when scrolling the range grid: a choice is made only on tap-and-release, and swiping only scrolls; the selected hand type and share stay fixed at the bottom of the coach panel and are shared by play teaching and review, and switching opponents clears old readings. See the 1.6.2 release notes.

1.6.1 fixes duplicate "Configure this opponent" buttons when a seat detail is reopened, old buttons pointing at the old seat, and buttons remaining into your own seat and the action log. See the 1.6.1 release notes.

The three computer levels now use different strategies: Beginner imitates wide calling and weak position awareness; Standard combines position, odds and draws; Advanced adds constrained bet-size comparison. Each computer chooses difficulty and passive-leaning / balanced / aggressive-leaning separately, on the new-table page "Opponents / Settings" or by tapping a seat. Settings can expand the measured hand strength with confidence intervals and scope, and does not map computer results to human ranks. See [Opponent Design and Evaluation](opponents.md) and the 1.6.0 release notes.

The Training Room supports practice sets of up to 5 questions by topic and source, answering first and then seeing advice; it can keep the original cards or resample unknown cards from ranges inferred from public actions, and continue from that decision to play the hand out against the computer. The original hand and branches are saved separately and can be switched in review. Review tools add favorites, tags, notes and key-decision jumps; history adds favorite, due-review and tag filters. Training records, real-hand statistics and local backup import / export are all connected. Details in the 1.5.0 release notes.

1.4.4 fixes two-way scrolling in teaching, adds explanations for specific decisions and combined history filters, and keeps the reading position on back. See the 1.4.4 release notes.

1.4.3 gives remaining stack, current bet and pot a unified look: large numbers, small units, warm gold amount plates, and native vector poker chips with edge markings. Large amounts use thousands separators, and the top "chips / BB" dual button switches units directly. See the 1.4.3 release notes.

1.4.0 adds the floating avatar coach in the table and its settings, three computer difficulty levels, stable hand IDs, split-pot notices and net win/loss animation; fixes multiway showdown display, six-seat seat layout and history card dragging. Raise shows four common preset sizes by street, and decision analysis compares the expected pot share with the call threshold at a glance. See the 1.4.0 release notes.

The previous version added weighted range analysis driven by public actions, a 169-class starting-hand range grid, independent teaching switches for play / review, and a CFR abstract solve limited to heads-up river spots. The UI shows reference frequencies, the actual solved range and model exploitability; other spots explicitly use heuristic advice. Computers moved to range-weighted simulation with limited samples and mixed action strategies, and are still not claimed to be GTO opponents. See [Strategy Design and Large-Model Evaluation](strategy.md) and the 1.3.0 release notes.

Phones and computers use portrait only. Desktop opens a 450×850 window by default; normal launch, Godot F5 and the run script use the same layout. When the window is enlarged or maximized, the game stays centered in the portrait area. Heads-up tables emphasize both players' cards, while 3–9 player tables use compact seats; tap a seat for details. At the bottom of the phone there are only three main actions: fold, call/check and raise; raise opens a panel to choose the amount, then confirm to submit. "More" includes settings, change table, history and log. The orientation switch entry has been removed.

Portrait history becomes hand cards that open on tap; the review analysis overlay shares the same step as the table, keeping community cards, timeline and replay controls visible. Settings scroll, with cancel and apply fixed at the bottom. Resizing the window does not switch layout or restart the hand; the BB / amount switch keeps the actual chips in the input. See the 1.2.1 release notes. 1.3.0 was installed and tried by the user on a phone; 1.4.3 completed desktop automation and actual render checks in this round, and phone feel still needs user confirmation.

The table now uses scalable original art: felt texture, multi-layer rails, real card faces and patterned card backs, seat badges and chip decoration. You can choose classic dark green or midnight blue, enable four-color suits, or turn off the light dealing animation. Review highlights the recommended action and equity figures separately.

Home "Settings" and table "More → Table Settings" enter the same settings directory, split into game pace, appearance & display, input protection, coach & teaching, computer opponents, data & backup, AI services & sparring, and hand evaluation. The new-table page links directly to per-opponent config. Returning from a settings detail keeps the draft; only save applies, and cancel discards changes. Restarting a table always confirms; all-in confirms by default, and can be turned off in settings. For later priorities, see [Development Roadmap](roadmap.md).

You can pick heads-up, 6-player or 9-player quick tables, or any count from 2–9; the count includes you and the computer opponents. Starting stacks can be 50, 100 or 200 BB each, blinds 5/10, no ante and no rake. Fully supports blinds, dealing, four betting rounds, fold/check/call/raise/all-in, showdown settlement and consecutive next hands.

Seats are arranged around the table in order, with you fixed at the bottom. The actor is marked with a gold outline and the winner with green; hole cards, chips and bet/fold/all-in states are shown separately. Each computer can configure decision ability and action style and receives only its own hole cards and public information; aggression is not the same as strength.

Completed hands save automatically. Tap "Review" to browse history, or "Review this hand" after settlement; supports step-by-step replay, play/pause, timeline, jumps by betting round and "My next decision". Only an actual showdown reveals the hole cards of opponents who have not folded. Valid JSON records from older versions open directly.

Tap the floating coach avatar on your turn to see advice in the table; you can also turn on automatic hints, or tap "Analyze this decision" at a review decision point: the local simulation shows the expected pot share, call threshold, recommended action and reason. Ranges start from a uniform deal prior, update from public position, stack depth and each action, and are sampled while excluding known cards and collisions between opponents. When heads-up on the river with no side pot and a full call possible, it also solves a restricted game with 8 strength buckets, giving reference frequencies and model EV for check, fold, call, 1/3 pot, 1/2 pot, full pot, effective all-in and reraise; fine mode adds 12 buckets, 96 range samples and up to three bets. These are references inside range and action abstractions, not full no-limit Texas Hold'em GTO. Teaching can be turned off at any time; ordinary replay and settlement are unaffected.

The current table saves automatically after actions; after restarting the app you can "Restore last table" from Home, and it stays paused at first. Table menu "Back to Home" keeps current progress, and Home "Continue game" returns to the original table. Background pause, corrupt-save notices, gameplay help and engine license have all been added. For full release notes, see the 1.0 release notes.

Betting supports chips / BB switching, typing amounts and a slider; preflop shows minimum / 2 / 2.5 / 3 BB, postflop shows minimum / 1/3 / 1/2 / pot, plus all-in. Quick actions only fill in the amount; the raise tap submits. Settings separates "game pace" (computer action interval) from "computer difficulty" (Beginner / Standard / Advanced). Fold fast-forward, display and protection options stay saved on the device.

The rules engine has been tested for main pot, side pot, short-stack all-in, odd-chip splits and multiway action order. Consecutive multiway hands still use simplified practice rules with a moving dealer; full tournament elimination / dead-button rules are not implemented.

Tech choices: Godot 4.7.2 standard + GDScript + Compatibility renderer. GDScript is Godot's built-in scripting language and needs no separate Python install. Android Studio provides the Android SDK and device tools; game scenes and code are edited in Godot.

## Getting Started

Open PowerShell in this directory:

```powershell
# Open the editor; then press F6 to run the current scene, or F5 to run the whole project
powershell -ExecutionPolicy Bypass -File .\tools\run.ps1 -Editor

# Run the portrait game directly (no extra arguments needed)
powershell -ExecutionPolicy Bypass -File .\tools\run.ps1

# Import assets, run rule regression tests, UI integration tests and the full-hand launch check
powershell -ExecutionPolicy Bypass -File .\tools\check.ps1

# Build a debug APK
powershell -ExecutionPolicy Bypass -File .\tools\export-android.ps1
```

`-ExecutionPolicy Bypass` applies only to this PowerShell launch and does not change the system execution policy.

APK path: `builds/android/somnicard-debug.apk`. It is for development testing, not a store release package.

Connect an Android phone: enable developer options and USB debugging on the phone, connect it with a data-capable USB cable, confirm the debugging authorization on the phone, then run:

```powershell
adb devices
# Run only when the device state shows device and there is exactly one target device
adb install -r .\builds\android\somnicard-debug.apk
```

## Project Structure

- `project.godot`: engine project entry.
- `scenes/main.tscn`: startup scene.
- `scripts/main.gd`: table screen, action buttons, computer action timer and record saving.
- `scripts/ui/home.gd`: portrait home screen, continue table and main feature entries.
- `scripts/ui/data_settings.gd`: local backup file operations and result feedback in Settings.
- `scripts/ui/table_view.gd`: 2–9 player ring seats and adaptive table display.
- `scripts/ui/bet_sizing.gd`: conversion between BB, pot fractions and legal bet totals.
- `scripts/ui/review.gd`: history list, replay, advice UI and gameplay help.
- `scripts/ui/sheet.gd`: scrolling bottom sheet and soft-keyboard space handling.
- `scripts/ui/settings.gd` / `preferences.gd` / `confirm.gd`: settings drafts, preference migration / saving and action confirmation.
- `scripts/ui/card_view.gd` / `seat_badge.gd` / `lobby_art.gd`: original scalable cards, badges and seating-page art.
- `scripts/poker/table.gd`: standalone multi-seat betting state machine and pot settlement.
- `scripts/poker/evaluator.gd`: best-five evaluation from five to seven cards.
- `scripts/poker/local_bot.gd`: local opponent that receives only its own information view.
- `scripts/poker/history.gd` / `session.gd`: record validation, deterministic rebuild, atomic saving and table restore.
- `scripts/poker/advisor.gd` / `fast_rank.gd`: step-isolated framed simulation, side-pot odds and teaching advice.
- `tests/`: rule, multi-seat simulation, UI operation, record saving and replay checks.
- `assets/`: icons and later art assets.
- `tools/`: run, check and Android packaging commands.
- `docs/roadmap.md`: phased implementation plan.
- `docs/environment.md`: local tool paths and check records.
- `docs/gameplay.md`: controls, rules design and later expansion notes.

## Playing the First Hand

1. Press F5 in Godot, choose the table type and starting stack, then tap "Start". You are the dealer on the first hand.
2. On your turn you can call/check, fold, raise or go all-in. Tapping BB or a pot-fraction preset first fills in the amount; the raise button submits.
3. The top bar switches chips/BB and pauses; the log opens from "More", while speed, fast-forward, color scheme and all-in confirmation are adjusted in "Settings". "Raise to" in the input is this round's total; the extra amount for this action is shown below.
4. After showdown, check the winner, hand type and split results on the table and in the log. Tap "Next hand" to continue with the same stacks.
5. When you are out of chips or only one player at the table has chips, "Reload and restart table" restarts all seats at the originally chosen stack depth.
6. "Change table" pauses the current hand; "Back to table" keeps stacks and the hand unchanged and discards temporary player count / depth. The current table is replaced only after starting and confirming the reset.
7. "Coach" opens the analysis of the current decision and does not bet for you; "Review" shows past complete hands. Teaching is switched separately in settings, and the BB / chips switch stays in sync with the main table.
8. After a restart you can "Restore last table" and tap "Continue" at the top to resume actions; starting a new table replaces the current autosave, while complete hand history is kept.

Table shortcuts: F fold, Space check/call, R focus the bet input, P pause. Shortcuts do not fire while typing in an input field.

On Windows, hand records are saved in `%APPDATA%\Godot\app_userdata\Somnicard\hands`. A full record is written when the hand ends and includes the deck and actions needed for replay; the current table is saved separately as `session.json` alongside. The computer and advice interfaces cannot access the full deck or other players' hole cards. Data stays on the device only; uninstalling the app or clearing app data may delete records.

## Development Boundaries

The first version uses virtual chips and offline 2–9 player No-Limit Texas Hold'em. The engine, computer strategies and teaching explanations are designed separately. An opponent can only get its own hole cards, community cards and public betting history. Review advice is computed from what was known at the time, avoiding using later cards to judge a decision.

Local rule strategy and win-rate estimation are practice aids and are not claimed to be optimal strategy or GTO. Future API keys are not written into the project or APK; an official online version would connect through a server-side proxy. Desktop automated tests, portrait and wide-window centering checks and Android debug package builds are complete; as arranged with the user, no physical-device acceptance was done in this round, so touch, Chinese fonts, soft keyboard, background restore and device performance still need real-device checks. The debug package is not a store release.

Official references: [Godot Download](https://godotengine.org/download/windows/), [Android export docs](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html), [Godot License](https://godotengine.org/license/). The in-app "Gameplay Help / About 1.0" includes offline license texts for the engine and third-party components.

Older version-by-version notes and test records are available in git history (commits before the 2026-10-31 cleanup).

# Somnicard

An offline portrait Texas Hold’em practice game built with Godot.

<img src="assets/branding/sleepy-card/previews/logo-mark.png" alt="Somnicard sleepy card logo" width="120">

A portrait Texas Hold'em practice game for Android: local computer opponents, a table-side coach, hand-by-hand review, topic training and lessons. It uses virtual chips and has no cash betting, payments or real-player online tables.

## Screenshots

| Home | 6-handed table · postflop | Learning Path |
|---|---|---|
| <img src="docs/images/home.png" alt="Somnicard home screen" width="260"> | <img src="docs/images/table.png" alt="6-handed table after the flop" width="260"> | <img src="docs/images/learn.png" alt="Learning Path and lessons" width="260"> |

Screenshots come from real in-game rendering at 390×844.

## Download

- [GitHub Releases · Latest](../../releases/latest)
- [Somnicard website · Download and version notes](https://somnicard.nightricecake.com/)

Each package comes with a SHA-256 checksum file. The release package name is `com.somnicard.game`, and it can coexist with the old trial package `com.somnicard.practice`. To move learning and hand records, first export a backup in the old version under "Settings → Data & Backup", then import it at the same place in the release version; confirm the records are restored before you decide to uninstall the old version. Device settings and the current regular table are not included in a learning backup.

## What's in the game

- Complete 2–6 player No-Limit Texas Hold'em practice tables. Set each opponent's name and choose from three difficulty levels and three aggression levels; 50/100/200 BB stack depths, fixed 5/10 blinds, no antes and no rake.
- Four betting rounds, legal raises, all-ins, side pots and splits, showdowns, win/loss notices, consecutive hands, background pause and resume; switch between chips and BB at any time. The main table animates dealing, chips moving into the pot and pot splits (can be turned off in Settings; Battery Saver turns them off automatically).
- A floating in-table coach and decision analysis that estimates equity and ranges from the information known at that moment; after settlement you can review the hand directly.
- Hand IDs, search, filters, favorites, notes, step-by-step replay and jumps to key decisions; the top of the review page shows the selected hand's net change, VPIP and PFR.
- The Training Room starts with one tap and auto-picks a set of 5 questions: first spots where you previously diverged from advice, then new spots from your weakest topics. Answer first, then see the three-level rating, the recommended action and the full reasoning; you can also play out the hand with your own choice.
- 12 lessons with 60 decision questions plus mistake review; course progress is saved and links into topic training; manual import / export of hands and learning backups.
- Sound effects, vibration, reduce motion, four-color suits, high contrast and Battery Saver; Home offers categorized settings, privacy, help, licenses and an on-demand diagnostic summary copy.

CFR analysis covers only heads-up river abstraction ranges and a limited betting tree; it is not full multiplayer GTO. Local opponent levels do not map to human skill ranks. See [Strategy notes](docs/strategy.md) and [Opponent evaluation](docs/opponents.md).

## Local development

Godot 4.7.2; both Windows PowerShell 5.1 (`powershell`) and PowerShell 7 (`pwsh`) work. In the commands below you can replace `powershell` with `pwsh`. For environment paths see [Development environment](docs/environment.md).

```powershell
# Run the game
powershell -ExecutionPolicy Bypass -File .\tools\run.ps1
# All rules, UI, save, strategy regression and startup checks
powershell -ExecutionPolicy Bypass -File .\tools\check.ps1
# Development debug APK; not a release build
powershell -ExecutionPolicy Bypass -File .\tools\export-android.ps1
```

Development logs, emulator records and candidate projects go in the ignored `.local/`; output packages go in `builds/`. Signing keys must never enter the project directory.

## Release process

For the full steps (checks, signed build, verification, server upload and GitHub Release) see [Release engineering](docs/release-engineering.md).

## Code entry points

| Location | Responsibility |
|---|---|
| `scripts/main.gd` | Navigation, table flow, opponent tasks and save coordination |
| `scripts/poker/` | Rules, hand types, strategy, history, review and training data |
| `scripts/product/academy.gd` | Bounded, auditable lessons and progress rules |
| `scripts/ui/` | Portrait table, Home, lessons, settings, coach and help |
| `native/android/` | Android render lifecycle fix |
| `tests/` | Rules / UI regression and isolated Android test entry points |
| `tools/` | Builds, asset generation, screenshots, tests and release verification |
| `site/` | Retained site packaging test fixtures; the live website is built in the server admin workspace and then uploaded |

Desktop data is in `%APPDATA%/Godot/app_userdata/Somnicard`; Android data belongs to each package. A full backup includes hidden hole cards, so keep it safe. Device settings and the current regular table are not included in a learning backup. The game does not go online; all records stay on this device only.

## License

The code and original art and audio assets are released under the [MIT License](LICENSE). The Godot engine is released under its MIT license; the in-game "Help & About" includes the license text; bundled third-party components keep their own licenses. See [Asset provenance](docs/assets-provenance.md) for sources.

See also [Product roadmap](docs/roadmap.md) and [Version history](docs/version-history.md).

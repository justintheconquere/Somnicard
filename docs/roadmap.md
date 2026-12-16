# Product Roadmap

## Current: 2.2.0 (2026-11-04)

The product is a personal poker practice room made for long-term use. The core loop is: open a table → make a decision → in-table explanation → review → same-topic training → back to the table. Computer opponents, the coach, review and learning all run on the device. 2.1.0 removed the online model service; no account is needed and records stay on the device only.

| Area | Work in this version | Status |
|---|---|---|
| Core gameplay | 2–6 player rules (since 2.2.0, formerly 2–9 players), split pots, saving and review | Released; table start, dealing and betting pass in the release-build emulator |
| Learning content | 12 lessons / 60 questions, mistake review, progress linked to training | Released |
| Training Room | One-tap start, automatic question picking, three-level rating with full reasons, spaced review of off-advice spots | Released in 2.1.2 |
| Strategy and coach | Short-stack all-in chart, 100 BB approximate opening chart, turn / river abstract CFR, difficulty-adjusted hand reading | Released in 2.2.0; turn-solve time on phones still to be measured on physical devices |
| Navigation and help | Five settings categories, layered help, diagnostic summary, backup notes | Released; official-site button updated |
| Presentation | sleepy card brand, dealing and chip animations, 5 sound effects, vibration | Released; on-device sound, vibration and GPU compatibility still to check |
| Stability and performance | Android background pause, sound stop and restore, 30 / 60 FPS | Existing implementation kept; full physical-device acceptance for 2.1.0 still to do |
| Privacy and security | Fully offline, backup boundaries, license attribution | Released; release APK requests only the vibration permission |
| Distribution | Dedicated signing key, new package name, non-debug APK, static checks | Published on the official site and GitHub Release; the release signing key must be kept for future builds |
| Official site | Download, migration notes, version checks, source entry | Live; maintained in the server admin workspace |
| Quality | Desktop regression and release-build emulator acceptance | 26 test suites passed before the 2.2.0 build; full physical-device acceptance still to finish |

For details see [Version History](version-history.md) and [Release Engineering](release-engineering.md); version-by-version test records are in git history. Released status does not mean all device acceptance is complete; backup migration, system file picker, background restore, vibration and different phone GPUs still need physical-device checks.

## Priorities After Release

1. Collect feedback from physical phones on rendering, keyboard, volume, vibration, battery life and system installation, and fix compatibility issues based on reproducible evidence.
2. Keep improving local opponents with reproducible offline match evaluations; do not equate difficulty levels with human skill.
3. Expand reviewed teaching spots; the Training Room already picks questions automatically by weak topics and review, and more built-in spots can be added later, avoiding equating wins and losses directly with good or bad decisions.
4. Gradually increase offline strategy abstraction coverage while always showing the range, compute budget and error; full multiplayer GTO needs separate research and a compute-architecture assessment.
5. New major features get their scope confirmed separately; unimplemented modules are not placed in the current navigation as placeholders, and removed online services are not listed as current capabilities.

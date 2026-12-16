# Release engineering

> **2026-10-31 server migration:** Release uploads use the release script in the server admin workspace (not in this repository). Download URLs have the form `https://somnicard.nightricecake.com/download/<filename>`, and the website home is `https://somnicard.nightricecake.com/`.

## Identity and upgrades

In-place Android updates must keep the package name and signing certificate. The old trial version uses `com.somnicard.practice`; the old certificate SHA-256 is `d12eb9b861ec51fd4ecef190bc003b2234b3be05babccb8f6df7019360d56c76`.

The 2.1.0 release uses a separate `com.somnicard.game` and a dedicated release signing key, and can coexist with the old trial version. Export a learning and hand backup from the old version under "Settings → Data & Backup", then import it at the same place in the release version; confirm the records are restored before you decide to uninstall the old version. Device settings and the current regular table are not included in a learning backup. Later release updates must keep the same release certificate and package name and increment versionCode.

References: [Android app signing](https://developer.android.com/studio/publish/app-signing), [Godot Android export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).

## 2.2.0 release record (2026-11-04)

- Includes the unreleased 2.1.3 (button standard, new table screen, history filters, recent performance, display size, etc.). 2.2.0 itself: max 6 players per table (breaking change), short-stack push-fold charts, 100 BB approximate opening chart, turn abstract CFR, coach hand reading, opponent-4, 15 BB tables, review chip animations, bundled Noto Sans CJK SC subset font; versionCode 32.
- The website and the [GitHub v2.2.0 Release](https://github.com/mcxddd/Somnicard/releases/tag/v2.2.0) have the same APK: SHA-256 `2a8f4d3269f29931fb148f4d495615b1267254492df6cbb864371ca46a96ed60`, 54,722,426 bytes; the download from the website was fetched and verified to match. The signing certificate is the same as 2.1.0 (`0914a276…09eb2`), so it can be installed over it. Tag `v2.2.0` points to `581afe1`; the checksums of 268 source files in the build record match that commit.
- Acceptance: 26 regression suites passed before packaging; after an in-place upgrade from the 2.1.3 test package on the emulator, the last table was kept, 15 BB / 6-handed tables started and short-stack coach advice worked, and the run log had no script errors.
- The first emulator acceptance found that Chinese punctuation directly after English letters or digits on Android rendered as a box (present since 2.1.x, for example a mixed "2.5 BB" turn prompt). System fallback fonts and the zh_CN locale were tried first without effect; finally the subset font was bundled as the first fallback font, and the line height was adjusted to match Microsoft YaHei so labels would not get taller; the rebuild then passed acceptance.
- The website also changed "from two to nine players" to "from two to six players" at the same time; committed locally in the server workspace, not pushed.

## 2.1.2 release record (2026-11-02)

- Training Room rework, unified UI standard and icons, data visualization, help Q&A, first-run onboarding and new illustrations; versionCode 30.
- The website and the [GitHub v2.1.2 Release](https://github.com/mcxddd/Somnicard/releases/tag/v2.1.2) have the same APK: SHA-256 `025af3515a7bde952938a13c843a031ea46d0006548eaba036b4a412edd72c41`, 53,639,296 bytes. The signing certificate is the same as 2.1.0 (`0914a276…09eb2`), so it can be installed over it.
- Acceptance: 23 regression suites passed before packaging; after an in-place upgrade from 2.1.1 on the emulator, the last table was kept and onboarding did not show; starting practice, answering and the result card in the Training Room worked; clearing data to simulate a fresh install showed the three-page onboarding, which the Back button can dismiss; no script errors in the run log.
- After the first build, the emulator showed the period at the end of the Training Room home description wrapping onto its own line; the copy was shortened and rebuilt; on rebuild, the first asset import failed intermittently once and passed on retry.

## 2.1.1 release record (2026-10-31)

- Bet amounts switch to a numeric keyboard, the Advanced computer opponent is upgraded to opponent-3, and Training Room and main.gd are split; versionCode 29.
- The website and the [GitHub v2.1.1 Release](https://github.com/mcxddd/Somnicard/releases/tag/v2.1.1) have the same APK: SHA-256 `6e52c0805828ca081e856b6337cd9ce5d56dbb0002b63e3575bf3ca60fd2ed84`, 52,813,357 bytes. The signing certificate is the same as 2.1.0 (`0914a276…09eb2`), so it can be installed over it.
- Acceptance: 23 regression suites passed before packaging; on the emulator, in-place upgrade from 2.1.0, save restore, starting a table and the raise panel worked; on a physical device the amount input opened a 9-key numeric keyboard.
- The first signed build returned non-zero intermittently at the first asset import step in the isolated project (no errors in the log); after cleaning the isolated directory, the retry passed. If it happens again, retry once first, then check `.local/release-logs/build-1.log`.

## 2.1.0 release record (2026-10-31)

- Source was published to the [public GitHub repository](https://github.com/mcxddd/Somnicard) under the MIT license; the [v2.1.0 Release](https://github.com/mcxddd/Somnicard/releases/tag/v2.1.0) attaches the release APK and checksum file.
- The website, GitHub and local APK all have SHA-256 `ed40594cfe7a7b36834120fca416278086663520bfe2b2319b618bbeef6782f8`, size 52,809,132 bytes; the website tail Range download was verified.
- Release signing certificate SHA-256: `0914a27626aa5e6375e925438dcdad64a2502d9cffc9133a799002b8c9509eb2`. Later versions should be compared with this fingerprint; do not regenerate the release key.
- The Release emulator acceptance in the handover record covers Home, starting a table, dealing and betting; there is no full on-device acceptance record for 2.1.0 yet. Backup migration, file picker, background restore, vibration and different phone GPUs still need on-device acceptance.
- This follow-up maintenance only fixes release tools and docs; it does not rebuild or replace the published APK, and does not move the `v2.1.0` tag.

## Local tools

- `tools/publish-release.ps1 -Stage Build|Github [-Version 2.1.0]`: reads `version/name` from `export_presets.cfg` by default; Build checks, builds the signed package and verifies it; Github pushes the version tag and creates a GitHub Release.
- `tools/release-signing.ps1 -Action Create`: only for first-time setup of release signing; this project already has a release key, so if it is lost restore it from backup and do not recreate it. Saves a random password through the current Windows user's DPAPI, creates an RSA 3072-bit PKCS#12 key in `%USERPROFILE%/.somnicard/signing`, restricts the directory ACL, and never overwrites existing files.
- `tools/release-signing.ps1 -Action Check`: verifies the saved password can open the key and prints the public certificate fingerprint; it does not build or upload an APK. Compare it with the release certificate fingerprint above.
- `tools/release-signing.ps1 -Action Build`: decrypts into the current process memory and supplies signing to Godot through specified environment variables; internally calls `tools/build-release.py --identity standalone --engine <Godot>` and clears the environment variables at the end. The password never enters the command line or export config.
- `tools/build-release.py --identity standalone|upgrade --engine <Godot>`: copies the release allowlist to an isolated directory, exports with `--export-release`, and generates source and APK fingerprint manifests. Releases use standalone; upgrade is only for workflows that keep the old package name and requires the caller to provide the original certificate environment variables.
- `tools/verify-release.py <APK> --build-tools <SDK build-tools directory> --package com.somnicard.game --certificate <public certificate SHA-256>`: checks non-debug, signature v2, version, ABI, minimum SDK, permissions, CRC, ZIP and 16 KB native library alignment, and exclusion of development files; only on success writes `.verified.json` and `<APK>.sha256`.

The signing directory defaults to `%USERPROFILE%/.somnicard/signing` and does not depend on AppData or any app's data directory. To use another existing signing directory, pass `-SigningDirectory <directory>` or the environment variable `SOMNICARD_SIGNING_DIR`. The directory must contain `somnicard-release.p12` and a `password.dpapi` that the current Windows user can decrypt. After migrating, run Check first; do not use Create to solve a missing path.

Build Tools is pinned to `%USERPROFILE%/DevTools/Android/Sdk/build-tools/36.0.0`. GitHub CLI prefers `gh` on PATH, otherwise `%USERPROFILE%/DevTools/gh/bin/gh.exe`; complete login before the Github stage, and make sure origin points to the target GitHub repository. Release scripts explicitly read the release notes as UTF-8 and work with both Windows PowerShell 5.1 and PowerShell 7.

DPAPI files are bound to the Windows identity and are not a cross-machine backup. Maintainers should separately store a recoverable encrypted key and password in an offline backup / password manager; never paste passwords into chat, websites, Git or release logs. If no recovery backup exists yet, record that clearly.

`site/` and `tools/prepare-site.py` are still used by the site packaging tests in `tests/release_tools_test.py`, so they are kept. The live website is built in the server admin workspace on a computer and then uploaded; it does not use this repository's site generator. The stale nginx config was removed.

## Release steps

1. Prepare the version: sync `config/version` in `project.godot` and `version/name` in `export_presets.cfg`, increment `version/code`, fill in `docs/release-notes/<version>.md`, and keep the `SHA-256: <pending>` placeholder line. Confirm the release signing key and recovery backup are ready.
2. Check → signed build → verify: run the command below in the project root. The script first runs `tools/check.ps1`, then `tools/release-signing.ps1 -Action Build`; it reads and prints the certificate SHA-256 from the generated APK via `apksigner verify --verbose --print-certs`, then passes it to `verify-release.py`, which verifies the fixed package name `com.somnicard.game`. It finally prints the APK path, byte count and file SHA-256. An explicitly specified Build version must match the project and export config.

   ```powershell
   pwsh -NoProfile -File tools/publish-release.ps1 -Stage Build
   ```

   Outputs are `builds/android/somnicard-<version>-release.apk`, the build manifest, the verification manifest and `<APK>.sha256`. An existing APK with the same name blocks a rebuild; do not overwrite a published package by accident. The certificate fingerprint read by the script must be compared by the maintainer with the saved release public key fingerprint; static verification does not replace identity confirmation and device acceptance.
3. Device acceptance: install and run the real Release package on its own and check signing, coexistence with the trial version, backup migration, input, file picker, background switching and restore. Android tests for new features use the isolated `com.somnicard.audit` and must not clear the production package; an emulator does not replace GPU, volume, vibration and system installer tests on a physical phone.
4. Server upload: use the release script in the server admin workspace to upload the accepted APK and checksum file and generate the website page. After upload, verify file size, full SHA-256 and tail Range download; the download URL is `https://somnicard.nightricecake.com/download/<filename>`. Server config and rollback are maintained in that workspace.
5. GitHub Release: confirm the source to release is committed and pushed and that the current HEAD is the commit the version tag should point to, then run the command below. The script requires the APK and `.sha256` to exist and match; it replaces the placeholder line in the notes with the real SHA-256, writes temporary notes to `.local/tmp/` and deletes them at the end. If there is no local tag yet, it runs `git tag v<version>`; then it runs `git push origin v<version>` and `gh release create v<version> <APK> <APK>.sha256 --title "Somnicard <version>" --notes-file <temporary notes>`. Confirm the GitHub Release assets match the server files.

   ```powershell
   pwsh -NoProfile -File tools/publish-release.ps1 -Stage Github
   ```

Upload only reviewed pages, screenshots, version metadata, the APK and checksum files; never upload user records, API Keys or signing files. The game has no auto-download or self-update background process; users choose to install updates from the website or GitHub Releases.

Server upload is not part of this release script; it is done by the release script in the server admin workspace.

# Local development environment

Initial environment check: 2026-10-21; tool paths and release signing directory updated: 2026-10-31. The early APK test records below keep their original versions; for the current release state see [Release engineering](release-engineering.md).

## Verified tools

| Tool | Version / path |
| --- | --- |
| OS | Windows 11 x64 |
| Godot standard edition | 4.7.2.stable.official.ed1daf0bf |
| Godot directory | `%USERPROFILE%\DevTools\Godot\4.7.2` (self-contained mode; the directory contains `_sc_`) |
| Android export templates | `%USERPROFILE%\DevTools\Godot\4.7.2\editor_data\export_templates\4.7.2.stable` |
| Java | Temurin OpenJDK 21.0.12.1 |
| JAVA_HOME | `%LOCALAPPDATA%\Programs\Java\jdk-21.0.12.1+1` |
| Android SDK | `%USERPROFILE%\DevTools\Android\Sdk` (user environment variable `ANDROID_HOME`) |
| SDK Platform | Android 36 |
| Build Tools | 36.0.0 (APK signing tool used here) |
| ADB | 37.0.1 |
| Git | 2.55.0.windows.3 |

The Godot archive and template archive were checked against the official SHA-512 checksums. Only matching-version Android template files are installed (debug, release, Gradle source, version); desktop development runs directly from the editor. The download cache is in `%LOCALAPPDATA%\Somnicard\downloads`.

The Godot editor settings already auto-detected the JDK and Android SDK and are stored in `%USERPROFILE%\DevTools\Godot\4.7.2\editor_data\editor_settings-4.7.tres`; the Android debug keystore is at `keystores\debug.keystore` in the same directory (test certificate SHA-256 `d12eb9b8…6c76`). Game runtime data (`user://`) is not affected by self-contained mode and remains in `%APPDATA%\Godot\app_userdata\Somnicard`.

2026-10-31: The toolchain moved from AppData to `%USERPROFILE%\DevTools`. The reason is that the Codex desktop app (MSIX) redirects writes to AppData into its private directory, so different programs see different SDKs, templates and signatures; DevTools is not affected by that redirection. The user environment variable `ANDROID_HOME` and the SDK path in PATH were updated to match.

2026-10-31: The working directory for release signing is unified at `%USERPROFILE%\.somnicard\signing` to avoid the desktop app's AppData redirection. Use `tools/release-signing.ps1 -Action Check` to check the key and password, and compare them with the release certificate fingerprint in [Release engineering](release-engineering.md). Do not put signing files in the project repository.

Android export uses the built-in template, so this round needs no NDK, CMake or Gradle setup. Re-check the required components later when using native plugins or a custom Gradle build.

## Initial environment verification results (0.0.1 history)

- Resource import completed with no script parse errors.
- The windowless startup check passed and the test deal callback works.
- Screenshots were rendered with real OpenGL to check that Chinese text and layout look correct on desktop.
- Debug APK export succeeded and Godot's signature check passed.
- APK: `builds/android/somnicard-debug.apk`, 57,025,468 bytes (initial environment verification build).
- Package name: `com.somnicard.practice`; version: `0.0.1`.
- Minimum API: 24; target API: 36; architectures: arm64-v8a, x86_64.
- Manifest includes the Home launcher alias and MAIN / LAUNCHER intent.
- No connected Android device was detected; on-device install, touch and performance verification have not been done.

## Follow-up verification steps for the initial environment (history)

1. Run the editor command in the README and press F5 in Godot.
2. The version at that time already reached a full heads-up table; use the Call/Raise buttons to start practicing.
3. Connect an Android phone, authorize USB debugging, install the APK and verify on the device.

## 0.1.0 full hand update

The 0.0.1 package size and screenshot records above belong to the environment setup stage. The 0.1.0 stage once produced a debug APK with versionCode 2, 57,054,627 bytes. At that stage, 8,156 rule-test assertions passed (including 270-hand, 2–9 seat simulations), 25 UI integration checks passed, and the full-hand startup check passed. Real rendering was checked on preflop and showdown screens; APK signature verification passed.

## 0.2.0 multiplayer table update (2026-10-22)

The APK at this stage was versionCode 3 / versionName 0.2.0, 57,075,580 bytes. It was re-exported and passed signature verification, and was confirmed to include the three new UI modules and to exclude tests, tools, docs or .local debug resources.

Last full check: 270-hand rule simulation, 8,149 rule checks, 25 existing UI integration checks, 1,253 multiplayer UI checks over 24 hands, and startup checks all passed. The multiplayer UI check count varies with random dealing and action count. A phone-layout test with the sidebar collapsed was also run.

Real rendering was viewed for the table selection page, 2/6/9-handed tables, 16:9 frames and a 1600×720 widescreen showdown frame. New tests cover BB unit conversion, half-pot/full-pot shortcuts, disabled illegal raises, pause/resume, cancelling a table change, keyboard focus trapping, seat bounds and no overlap.

ADB still detected no Android device; the APK is installable, but on-device touch, fonts, performance and screen safe areas still need device verification.

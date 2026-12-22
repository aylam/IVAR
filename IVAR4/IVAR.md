# Ivar's Assistant 4.1 for Android ARM64

Based on GymMane by InlitX

Modified 16 December 2026. GPL-3.0-only plus the original attribution terms. See LICENSE, ADDITIONAL_TERMS.md and CREDITS.md. Keep private exercise media and workout materials private unless authorized to redistribute them.

GymMane release 2.9.0 at https://github.com/InlitX/GymMane revision 782a9960eac14ac7009f43ea1987556c5fada6d7 is the base. The Flutter entry point includes Android Dart plugin registration. Home uses screens/ivar_screen.dart, state/ivar_state.dart and catalog/ivar.dart. Plan workouts are materialized as editable routines when first saved or started. The built-in catalog adds IVAR movements, video playback uses the existing exercise media component, festive effects are disabled and settings favor reduced effects.

The Android host, native plugins, engine and existing Flutter assets come from the matching official ARM64 release. Our Flutter application code is compiled from this source with Flutter 3.41.9. Legacy.java reads the previous installation's WebView localStorage once, locally, before launching the normal Flutter activity. Import in IVAR plans is opt-in. Only dated checked sets enter history. Duration defaults to zero for historical sessions. Old data remains private to the installation. Separate IVAR Studio and GymMane installs have separate app storage. This port does not migrate all settings, daily check-in details, undated older sets or unfinished timers. Wearable, cloud, NFC, Health Connect and package-specific external integrations are unverified.

## Rebuild on Windows

Use PowerShell 7 from the parent of IVAR4. The working tree includes generated Dart catalog sources. No need to run generation scripts. Extract Flutter 3.41.9 to build/flutter, JDK 17 to build/jdk-17*, Android platform 35 to build/android-35, SDK build tools 35 to build/android-15 and Apktool 2.12.1 to build/apktool.jar. Copy Flutter's bin/cache/artifacts/engine/android-arm64-release/windows-x64/gen_snapshot.exe to build/aot. Use the official GymMane-arm64-v8a.apk from release v2.9.0 with SHA256 ED732E34FBA8512F8E921DAAC45B1C237CB552A2CC86695672DD13CEB9AC385E. Use a fresh directory. Provide your own signing key build/ivar.jks and password file build/keypass outside the source tree. Replacing the original key prevents an in-place update.

    . ./IVAR4/env.ps1
    java.exe -jar build/apktool.jar d -p build/fw -s build/GymMane-arm64-v8a.apk -o build/phone4
    Push-Location IVAR4
    dart.exe pub get --enforce-lockfile
    Pop-Location
    New-Item -ItemType Directory -Force build/ivarmedia
    tar.exe -xf IVAR-4.1.apk -C build/ivarmedia assets/flutter_assets/ivar
    ./IVAR4/compile.ps1
    ./IVAR4/package41.ps1

The supplied media extraction step copies the user's own exercise clips and thumbnails from the built APK. Alternatively place the originals in mobile/assets/clips and mobile/assets/thumbs. Run IVAR4/check.ps1 and IVAR4/ui.ps1 from the parent directory to test with the Flutter engine. The APK signing process uses the package fit.ivar.tracker, version code 13.


Version 4.1 adds a local Android video activity (Clip.java), a plan cover and next-workout card, muscle activity map, set-based progression feedback and session breakdown. Achievements are disabled and default photos removed. 12weeks retains exercise timers. The other six IVAR programs inherit GymMane rest settings. Run verify.ps1 and summary41.ps1 from the project root for the additional Flutter checks. Use the APK packaging script to register the native player.

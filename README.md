# Ivar’s Assistant

Private Android source project for IVAR 4.7.

- `IVAR4/` contains the Flutter source and Android build scripts.
- `mobile/assets/clips/` and `mobile/assets/thumbs/` contain the exercise media.
- `build/phone4/` contains the Android shell required by the custom packaging script.

The Flutter compiler, Android SDK, JDK, APKtool and matching AOT tools are installed separately. The existing PowerShell scripts expect these under `build/`. Configure `IVAR4/env.ps1` for your machine. The release signing keystore and password are deliberately excluded. Supply your existing local `build/ivar.jks` and `build/keypass` when signing an update. Keep them private and backed up.

See `IVAR4/LICENSE`, `IVAR4/ADDITIONAL_TERMS.md` and `IVAR4/CREDITS.md` for upstream licensing and attribution.

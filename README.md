# ILCKL Scanner

Production Flutter QR check-in scanner app for **Pertubuhan Kehidupan Berdikari OKU KL (ILCKL)** (`PPM-007-14-09062026`).

## Features

- **Dual Sign-In**:
  - **ILCKL Login**: Email + password backed by Supabase Auth with single-flight token refresh.
  - **Clerk Sign-In**: Passwordless 6-digit email verification code (`email_code`).
- **QR Check-In Scanner (`/scan`)**:
  - `mobile_scanner` viewfinder with torch toggle and camera switch.
  - Manual `PAR-XXXXXX` entry and Continuous Wedge Mode for Bluetooth/USB barcode scanners.
  - 3-second per-code debounce, audio + haptic + TalkBack/VoiceOver announcements.
  - Accommodation & dietary alerts, preset group chip selector, 300-character desk note editor, and Undo Check-In.
- **Checked-In List (`/check-ins`)**:
  - Displays scanned (`checked_in`) participants with progress counter (`{checkedIn} / {total}`).
  - Live search, group chip filter, lifecycle-aware 10-second polling, and offline read-only cache.
  - Tap any row to edit group, update desk note, or undo check-in.
- **Settings (`/settings`)**:
  - Account details, Switch Account, Sign Out.
  - Language (`English` / `Bahasa Melayu`), Theme (`System` / `Light` / `Dark`), Audio Chimes, Haptic Vibration, Continuous Wedge Mode, Clear Cached Data, and About.
- **Production-Only Configuration**: No API keys, server URLs, UUIDs, or local/debug presets are exposed in the UI. All traffic uses HTTPS.

## Build & Verify

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test

# Production arm64-v8a release APK (R8 + resource shrinking + obfuscation)
flutter build apk --release --split-per-abi --target-platform android-arm64 --obfuscate --split-debug-info=build/app/outputs/symbols
```

*(Release APK uses debug signing until a dedicated release keystore is configured in `android/key.properties`. App ID remains `my.org.ilckl.admin` for in-place upgrades.)*

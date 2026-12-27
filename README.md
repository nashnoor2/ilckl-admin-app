# ILCKL Admin App

Unified Flutter admin & check-in app for **Pertubuhan Kehidupan Berdikari OKU KL (ILCKL)** (`PPM-007-14-09062026`), connecting to:

- **DET Event API**: `https://events.ilckl.org.my/api/v1`
- **ILCKL Membership API**: `https://admin.ilckl.org.my/api/v1`

## Features

- **Connection Setup**: Environment presets (`Production`, `Local iOS`, `Local Android`, `Custom`), flexible Setup QR import (`JSON`, URI params, or plain `detevt_*` token), reachability & token check.
- **DET Events**: Event Day pinned CTA banner (`phase == "during"`), adaptive tablet split view, scope-gated Event Stats (`stats:read`) and Audit Logs (`audit:read`).
- **Live QR Check-In Scanner**: `mobile_scanner` camera viewfinder (torch & camera switch), manual `PAR-XXXXXX` & Continuous Wedge Mode input, 3-second per-value debounce, audio + haptic + TalkBack/VoiceOver announcements, rose accommodation/dietary alerts, group chip assignment, 300-char desk note, and undo.
- **Roster & Walk-In**: Live KPI strip, search debounce, status/group filters, lifecycle-aware 10-second polling, atomic read-only offline cache, and quick walk-in registration.
- **ILCKL Membership**: Plain `Dio` auth with single-flight JWT refresh (`/auth/login`, `/refresh`, `/logout`), public membership tier catalog, application form, profile editing (allowlisted `PATCH /me`), digital membership card (`GET /me/card`), and typed `MemberAdminRepository` ready for upcoming `/api/v1/admin/*` routes.
- **Localization & Accessibility**: Bilingual **English / Bahasa Melayu** (`en`/`ms`), Light/Dark/System themes, high-contrast WCAG AA tokens, 48×48dp minimum touch targets, dynamic text scaling.

## Security Notes

- No `SUPABASE_SERVICE_KEY`, `TICKET_SIGNING_SECRET`, or database credentials are embedded in this repository.
- `detEventDio` and `ilcklAdminDio` are isolated so tokens never cross hosts.
- Release builds enforce HTTPS for non-localhost URLs; cleartext HTTP is enabled only in `android/app/src/debug/AndroidManifest.xml`.

## Development

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
```

For local dev against localhost backends, use `--dart-define` or the in-app **Connection Setup** presets (`:8417` for DET Event, `:8485` for ILCKL Admin).

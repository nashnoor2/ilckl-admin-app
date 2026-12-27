# ILCKL Admin App

Unified Flutter admin & check-in app for **Pertubuhan Kehidupan Berdikari OKU KL (ILCKL)** (`PPM-007-14-09062026`), connecting to:

- **DET Event API**: `https://events.ilckl.org.my/api/v1`
- **ILCKL Membership API**: `https://admin.ilckl.org.my/api/v1`

## Authentication

- **Supabase Unified Login (Primary)**: One login via `https://admin.ilckl.org.my/api/v1/auth/login` authenticates both **Membership** and **DET Event** (verified via ES256 JWKS + `public.members.is_admin ∈ {1, 2, 3}` with 60s cache + `user_roles.supabase_user_id` UUID binding). Both `ilcklAdminDio` and `detEventDio` share a single-flight `SupabaseTokenRefresher`.
- **Clerk Email OTP (Secondary)**: Passwordless 6-digit email verification code login for `det-event` (`clerk_auth`, live issuer `https://clerk.events.ilckl.org.my`, default `pk_live_...` key). Override with `--dart-define=CLERK_PUBLISHABLE_KEY=...` or in **Server & Clerk Key**.
- **Client-Safe Public References**: `SUPABASE_URL` (`https://livhasrnuadbjbouflbi.supabase.co`), `SUPABASE_JWT_ISSUER` (`.../auth/v1`), and `SUPABASE_PUBLISHABLE_KEY` (`sb_publishable_*`, `apikey` header only).
- **Copyable Supabase User UUID**: Shown in `EventAccessGate` (when role is `"member"`/`"participant"` or email is unconfirmed) and **Settings** to streamline UUID binding in `det-event` **Admin → Users**.

## Features

- **DET Events**: Event Day pinned CTA banner (`phase == "during"`), adaptive tablet split view, scope-gated Event Stats & Audit Logs (`admin` role).
- **Live QR Check-In Scanner**: `mobile_scanner` viewfinder (torch & camera switch), manual `PAR-XXXXXX` & Continuous Wedge Mode input, 3-second per-value debounce, audio + haptic + TalkBack/VoiceOver announcements, rose accommodation/dietary alerts, group chip assignment, 300-char desk note, and undo.
- **Roster & Walk-In**: Live KPI strip, search debounce, status/group filters, lifecycle-aware 10-second polling, atomic read-only offline cache, and quick walk-in registration.
- **My Event Tickets (`/tickets`)**: `GET /api/v1/me/tickets` QR ticket cards (`v1.*` or `PAR-XXXXXX`), user-scoped offline cache, and fullscreen white **Expand QR** modal for all signed-in roles (`member`, `participant`, `staff`, `admin`).
- **ILCKL Membership**: Public tier catalog, application form, profile editing (allowlisted `PATCH /me`), digital membership card (`GET /me/card`), and typed `MemberAdminRepository` ready for upcoming `/api/v1/admin/*` routes.
- **Localization & Accessibility**: Bilingual **English / Bahasa Melayu** (`en`/`ms`), Light/Dark/System themes, high-contrast WCAG AA tokens, 48×48dp minimum touch targets, dynamic text scaling.

## Security Notes

- No `SUPABASE_SERVICE_KEY`, `TICKET_SIGNING_SECRET`, `sk_*` Clerk keys, or database credentials are embedded in this repository.
- Release builds enforce HTTPS for non-localhost URLs; cleartext HTTP is enabled only in `android/app/src/debug/AndroidManifest.xml`.

## Development

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test

# Smallest per-ABI release APKs (R8 + resource shrinking + icon tree-shaking)
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/app/outputs/symbols
```

*(Optional: adding `dev.steenbakker.mobile_scanner.useUnbundled=true` in `android/gradle.properties` saves ~5 MB per ABI by using Google Play Services ML Kit instead of the bundled offline model.)*

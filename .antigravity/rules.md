# SalonBookingKH — Antigravity Project Rules

## Design Reference Source
- All 64 visual reference screens are located at:
  `design_reference/stitch_salonbookingkh_mobile_app_design/<screen_folder>/code.html`
- Match the exact Khmer copy, layout hierarchy, card density, spacing, and icons from each `code.html`.

## Design System Tokens (Never Hardcode Raw Hex Colors in Widgets)
- Always use `AppColors` from `lib/core/theme/app_colors.dart`:
  - `surface`: `#FAF5F2`
  - `surfaceContainer`: `#FFFFFF`
  - `surfaceContainerLow`: `#F5F0ED`
  - `primary`: `#E295A8`, `onPrimary`: `#1F1F1F`
  - `primarySoft`: `#F6D6DE`, `onPrimarySoft`: `#7D2E46`
  - `accentText`: `#7D2E46`
  - `onSurface`: `#1F1F1F`, `onSurfaceMuted`: `#6E6A6B`
  - `outline`: `#E6E2DF`, `inputBorder`: `#EFE7E4`, `outlineVariant`: `#F3DDE1`
  - `success`: `#1F502B`, `error`: `#BA1A1A`
- Radius scale: `8` (sm), `12` (default), `14` (input), `16` (md), `18` (card), `20` (lg), `24` (xl), `9999` (pill).

## Khmer-First Localization & Typography
- Default locale: `Locale('km')`; supported locales: `[Locale('km'), Locale('en')]`.
- Primary font: `Noto Sans Khmer` (display headings may pair with `Red Hat Display`, body with `Commissioner`, booking codes/OTP/KHQR amounts with `Reddit Mono`).
- All Khmer text styles must use `height: 1.55` to prevent subscript (`ជើងអក្សរ`) and vowel clipping.
- Pill buttons and chips must have at least `EdgeInsets.symmetric(vertical: 14, horizontal: 20)`.
- Show dual currency (`USD` + `KHR` at `$1 = 4,000៛`) wherever prices appear.

## Architecture & Routing
- Use `flutter_riverpod` for state management and `go_router` for navigation.
- Never call `FirebaseFirestore.instance` or `FirebaseAuth.instance` directly inside UI widgets; route all data access through repositories in `lib/features/*/data/` or `lib/core/repositories/`.
- Always register static routes (e.g., `/owner/bookings/walk-in`) before dynamic `:id` routes (`/owner/bookings/:id`).
- Wrap any debug role switcher in `if (kDebugMode)`.
- Run `flutter analyze` after each task and fix all warnings/errors before finishing.

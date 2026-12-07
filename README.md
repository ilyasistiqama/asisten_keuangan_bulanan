# Asisten Keuangan Bulanan

Personal, offline envelope-budgeting app for Android: monthly "pos anggaran" (envelopes),
payday wizard, spending pace and reports. Single user, data stored locally in SQLite.

Product spec (Indonesian, user-facing decisions): [`docs/SPEC.md`](docs/SPEC.md).

## Toolchain

Flutter is pinned per project with [FVM](https://fvm.app) (`.fvmrc` → 3.50.2), so other
projects keep using the global SDK.

```sh
dart pub global activate fvm          # once
fvm install                           # installs the pinned version
fvm flutter pub get
fvm dart run build_runner build       # regenerate drift code after schema changes
fvm flutter test
fvm flutter run                       # device/emulator connected
fvm flutter build apk --release
python3 tool/generate_icon.py         # regenerate launcher icons + splash logos (needs Pillow)
```

If `fvm` is not on your PATH, add `$HOME/.pub-cache/bin` to it.

## Conventions

- All code, file names, identifiers, comments and tests are in **English**.
  Only user-facing text (UI strings, user-visible error messages, seed names) is Indonesian.
- Money is always an `int` in rupiah.
- **No personal data in the repo** (it is public): seed and test data are fictional.
  Real records, exports and backups go in `private/` (git-ignored).
- Balances are never stored — they are derived from allocations, expenses and movements
  (`lib/domain/summary.dart`).

## Layout

```
lib/
  app/            MaterialApp, go_router config, theme, app lock gate
  data/           drift database, repository (all writes), first-launch defaults + demo data
  domain/         pure logic: cycle summary, spending pace, payday evaluation
  services/       notifications, biometric lock, backup/CSV via share sheet
  state/          Riverpod providers (re-query on every DB change)
  ui/             shared widgets, action sheets, screens,
                  responsive.dart (breakpoints), splash.dart (Flutter side of the splash)
assets/icon/      splash logo (bundled), Play Store icon, icon preview (not bundled)
tool/generate_icon.py   draws every launcher icon and splash logo from code
test/ledger_test.dart     ledger scenarios on fictional demo data, checked to the rupiah
test/app_smoke_test.dart  widget tests: tabs, forms, help, and phone/tablet/landscape layouts
```

## Responsive layout

Breakpoints live in `lib/ui/responsive.dart` (Material 3 window sizes):

| Window width        | Navigation                                   | Content                      |
|---------------------|----------------------------------------------|------------------------------|
| < 600dp (phones)    | bottom bar, centre "Catat" button            | full width                   |
| ≥ 600dp (tablets, foldables, landscape phones) | `NavigationRail`, "Catat" on top | centred, max 720dp      |
| ≥ 1100dp            | rail extended with labels                    | centred, max 720dp           |

- Every route is wrapped in `ResponsiveFrame` (in `lib/app/router.dart`), so new screens
  get the max width for free — register them the same way.
- System font scaling is honoured up to 1.4× (`maxTextScale`).
- Rows that hold text next to other content use `Expanded` / ellipsis / `FittedBox`;
  `test/app_smoke_test.dart` checks a 320dp phone at 1.5× text, a tablet and a landscape
  phone for overflow. Widget tests run at 412×915 by default (`pumpApp(size: …)`).

## Launcher icon & splash screen

Brand colours: emerald `#059669` → sky `#0284C7` (`brandGradient()` in `lib/app/theme.dart`).

- **Icon**: adaptive icon (`mipmap-anydpi-v26`) with gradient background, white wallet
  foreground and a monochrome layer for Android 13+ themed icons; legacy square/round PNGs
  for older launchers. All PNGs come from `tool/generate_icon.py` — edit the drawing there and
  re-run it instead of editing images by hand. Play Store icon: `assets/icon/play_store_512.png`.
- **Splash**: native splash on emerald with the wallet logo — Android 12+ via
  `values(-night)-v31/styles.xml`, older versions via `drawable*/launch_background.xml`.
  Flutter continues the identical screen (`BrandSplash`, `lib/ui/splash.dart`) while the app
  lock setting is read, then fades into the app. There is no artificial delay; the native
  splash covers `main()` start-up (database, seed, reminders). Colour is defined in
  `android/app/src/main/res/values/colors.xml` and `splashBackground` — keep both in sync.
- After changing icons, uninstall the old build: launchers cache icons.

## Domain glossary

| UI (Indonesian)      | Code             |
|----------------------|------------------|
| Pos anggaran         | `Envelope`       |
| Kelompok             | `EnvelopeGroup`  |
| Siklus               | `Cycle`          |
| Gajian               | `payday`         |
| Talangi / pindah     | `transfer`       |
| Dana masuk           | `income`         |
| Dana mengendap       | `reserve`        |
| Tujuan transfer      | `Destination`    |
| Potongan / tambahan  | `SalaryItem` (deduction / addition) |
# asisten_keuangan_bulanan

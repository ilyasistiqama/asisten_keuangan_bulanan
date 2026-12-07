# Asisten Keuangan Bulanan

Personal, offline envelope-budgeting app for Android. Replaces a Gemini chat that
tracked monthly "pos anggaran" (envelopes). Single user, data stored locally in SQLite.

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
```

If `fvm` is not on your PATH, add `$HOME/.pub-cache/bin` to it.

## Conventions

- All code, file names, identifiers, comments and tests are in **English**.
  Only user-facing text (UI strings, user-visible error messages, seed names) is Indonesian.
- Money is always an `int` in rupiah.
- Balances are never stored — they are derived from allocations, expenses and movements
  (`lib/domain/summary.dart`).

## Layout

```
lib/
  app/            MaterialApp, go_router config, app lock gate
  data/           drift database, repository (all writes), first-launch seed
  domain/         pure logic: cycle summary, spending pace, payday evaluation
  services/       notifications, biometric lock, backup/CSV via share sheet
  state/          Riverpod providers (re-query on every DB change)
  ui/             shared widgets, action sheets, screens
test/ledger_test.dart   replays the Gemini log (docs/rekap_*.md) and checks every number
```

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

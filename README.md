# Crypto Tracker App

Flutter take-home scaffold: **clean architecture**, **MVVM (`Bloc<Event, State>`)**, **Dio**, **Drift** (SQLite), **GetIt** DI, localization (English + Burmese `my`), and **system light/dark** themes.

## Features (skeleton baseline)

| Area | Implementation notes |
|------|----------------------|
| List | Paginated CoinGecko `coins/markets`, pull-to-refresh (clears SQLite markets cache pages), trending row, global headline, search debounce + `/search` fallback |
| Detail | CoinGecko `/coins/{id}` with persisted JSON |
| Favorites | Drift `favorites` table + reactive id stream |
| Offline | Cached JSON in Drift; repository falls back when requests fail |
| Themes | `ThemeMode.system` |
| i18n | `lib/l10n/app_en.arb`, `lib/l10n/app_my.arb`, generated `AppLocalizations` |

## Architecture

Layers under `lib/`:

- **`domain/`** — entities, `CryptoRepository` contract, use cases  
- **`data/`** — DTOs, `CoinRemoteDataSource` (Dio), `CoinLocalDataSource` (+ Drift DAO), `CryptoRepositoryImpl`  
- **`presentation/`** — pages + Bloc/Event/State per feature (`coin_list`, `coin_detail`)  
- **`di/injection.dart`** — GetIt wiring  
- **`core/`** — API constants, `Dio` factory, `NetworkInfo`, `Failure`/`Result`

### Why JSON cache rows in SQLite?

Rather than normalized `coins`/`markets` rows, Markets/Trending/Global/Detail payloads are stored as **`payload_json` + composite keys**. This satisfies the offline requirement quickly, avoids heavy migrations during the assignment window, and still demonstrates a proper database layer alongside favorites.

Network images use `Image.network`; in tests we avoid spinning up Drift/native timers by relying on isolated unit/widget smoke tests rather than pumping the entire `CryptoApp` with SQLite.

### Tests (TDD-friendly entry points)

- `test/domain/get_markets_page_use_case_test.dart`
- `test/presentation/coin_list_bloc_test.dart`
- `test/widget_test.dart` (minimal UI smoke)

## Setup

Requires Flutter SDK **3.x** matching `pubspec.yaml` (`sdk: ^3.11.5`).

```bash
flutter pub get
dart run build_runner build   # regenerates Drift *.g.dart if you change schema
flutter run
```

## CI

GitHub Action at `.github/workflows/flutter_ci.yml` runs `pub get`, `build_runner`, `flutter analyze`, and `flutter test`.

## API

[CoinGecko](https://www.coingecko.com/) public API — no key required. Base URL is configured in `lib/core/constants/api_constants.dart`.

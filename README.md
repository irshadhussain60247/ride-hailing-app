# RideFlow – Ride-Hailing Rider Application (Flutter)

A production-quality Flutter rider application built with **MVVM + Clean Architecture** and **Riverpod**, featuring REST API integration via **Dio**, real-time **WebSocket** ride lifecycle simulation, idempotent booking, and comprehensive reliability edge-case handling.

---

## Architecture

The codebase is organized into four strict layers:

- **`lib/core/`**: Shared infrastructure, design tokens (`AppColors`, `AppTheme`, `AppTypography`, `AppSizes`), Riverpod DI container (`injection_container.dart`), `DioClient` with auth & exponential-backoff `RetryInterceptor`, `RealtimeSocketService` contract, `LocalStorageService` (`FlutterSecureStorage` + `SharedPreferences`), named routing (`RouteGenerator`), and environment configuration (`ApiEndpoints`).
- **`lib/domain/`**: Pure Dart business logic — immutable entities (`RideEntity`, `DriverEntity`, `RideCategoryEntity`, `LocationEntity`, `FareEstimateEntity`, `UserEntity`), `RideStatus` state-machine transition guards (`canTransitionTo`, `isCancellable`, `isTerminal`), repository contracts, and single-responsibility UseCases.
- **`lib/data/`**: JSON-serializable DTO models, mappers (`Model <-> Entity`), local & remote data sources, `MockBackendInterceptor` (full in-memory REST server wired inside Dio), and `MockWebSocketService` (real-time ride lifecycle emitter).
- **`lib/presentation/`**: Riverpod `StateNotifier` ViewModels (`AuthViewModel`, `RideViewModel`), immutable UI states (`AuthState`, `RideUiState`), reusable design-system widgets (`app_widgets/` & `ride/`), and all 10 screens.

---

## Setup & Running

### Prerequisites
- Flutter SDK `>= 3.10.0` (tested on Flutter `3.38.7`, Dart `3.10.7`)

### Install Dependencies & Run
```bash
flutter pub get
flutter run
```

### Environment Configuration (`--dart-define`)
No API keys or secrets are committed to the repository. By default, the app runs against the built-in **Mock REST & WebSocket Backend** and an interactive **custom-painted vector city map** so it works 100% out of the box.

Optional build-time flags:
```bash
flutter run \
  --dart-define=APP_ENV=staging \
  --dart-define=USE_MOCK_BACKEND=false \
  --dart-define=GOOGLE_MAPS_API_KEY=your_maps_key_here
```

---

## API Integration & Mock Backend

All 5 required REST endpoints are executed through `DioClient` and handled by `MockBackendInterceptor` when `USE_MOCK_BACKEND=true`:

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| `POST` | `/api/rides/estimate` | Haversine distance, ETA, and 4-tier fare calculation |
| `POST` | `/api/rides` | Creates ride with `Idempotency-Key` deduplication |
| `GET` | `/api/rides/{id}` | Retrieves latest ride snapshot (used on app resume) |
| `POST` | `/api/rides/{id}/cancel` | Cancels ride (returns `409 Conflict` if already completed) |
| `GET` | `/api/drivers/nearby` | Returns nearby online drivers around pickup coordinates |

---

## Reliability & Edge Cases Covered

1. **Double-tap / Duplicate Booking Prevention**: `RideViewModel.bookRide()` enforces an `isBooking` lock, blocks booking if a non-terminal ride exists, and attaches a persistent `Idempotency-Key` header per booking intent.
2. **Offline / Timeout Recovery**: `RetryInterceptor` retries `GET` and idempotent `POST` requests with exponential backoff (`500ms`, `1s`, `2s`), surfacing actionable retry UI on failure.
3. **Driver Cancellation**: WebSocket `driverCancelled` event displays a recovery dialog allowing one-tap re-booking or returning home.
4. **Driver Location Dropout**: `RideViewModel` runs an 8-second stale-location watchdog timer; if GPS updates stop arriving, a non-blocking warning banner informs the rider.
5. **App Background / Resume**: `WidgetsBindingObserver` in `main.dart` triggers `onAppResumed()` to resync active ride state via `GET /api/rides/{id}`, and `LocalStorageService` persists active ride snapshots across process restarts.
6. **Unexpected API Responses**: `RideRemoteDataSource` validates JSON structure defensively and maps malformed payloads to `UnexpectedResponseFailure`.
7. **Cancel Already-Completed Ride**: Blocked both in `CancelRideUseCase` (`InvalidStateFailure`) and on the mock server (`409 Conflict`).

You can test these live in the app via the **Science/Beaker icon** on the Home screen or the **Bug icon** on the Live Tracking screen.

---

## Running Automated Tests

```bash
flutter analyze
flutter test
```
*(If running in a proxied local environment where `127.0.0.1` is intercepted, run `NO_PROXY=127.0.0.1,localhost flutter test`.)*

Test coverage includes:
- `test/domain/ride_status_test.dart`: State-machine transition rules & cancellation guards
- `test/data/ride_api_and_error_handling_test.dart`: Fare estimation, idempotency keys, completed-ride cancellation guard, offline & malformed-schema error mapping
- `test/presentation/ride_viewmodel_test.dart`: Booking flow, double-tap prevention, cancellation
- `test/widget_test.dart`: `HomeView` and `RideSelectionView` widget tests

---

## Known Limitations & Future Improvements

- **Map Tiles**: Uses a custom-painted vector map by default when `GOOGLE_MAPS_API_KEY` is omitted; adding a real key enables live `GoogleMap` tiles and polyline rendering via Google Directions API.
- **WebSocket Transport**: `MockWebSocketService` simulates server push events; swapping in `IOWebSocketChannel` behind `RealtimeSocketService` enables live backend streaming with zero ViewModel changes.
- **Location Permissions**: Production builds should integrate `geolocator` for live device GPS coordinates and permission prompts.

---

## AI Tool Disclosure

AI-assisted development tools (Antigravity) were used during development for scaffolding boilerplate, structuring Clean Architecture layers, and generating initial test cases, with all architecture decisions, state-machine guards, and reliability checks reviewed and verified via `flutter analyze` and `flutter test`.
# ride-hailing-app
# ride-hailing-app

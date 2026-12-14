# Interview code walkthrough and study notes

This guide is a map for understanding the project. It is not a substitute for running the app, reading the implementation, or being able to explain each decision in your own words.

## Application startup

1. `main()` calls `WidgetsFlutterBinding.ensureInitialized()` because plugin-backed preferences and platform services are used.
2. `ChangeNotifierProvider` creates `AppState`; `init()` reads persisted theme and balance preferences and then loads the dashboard.
3. `WiremitApp` listens to `AppState` and chooses system, light, or dark `ThemeData` from `WmTokens`.
4. `HomeShell` owns the three main destinations. `IndexedStack` preserves each tab's widget subtree while switching tabs.

## State and data

- `AppState` in `lib/app/app_state.dart` is the UI-facing state holder. It contains the repository, loading/error state, sample dashboard data, preferences, and local debug switches.
- `DashboardRepository` is the abstraction boundary. The UI does not load assets directly.
- `AssetDashboardRepository` simulates latency, optionally throws a controlled error, loads `assets/data/dashboard.json`, and maps it to typed models.
- `DashboardData` and `ActivityItem` are immutable value objects. `copyWith` produces updated dashboard snapshots when a flow changes wallet or identity status.
- `WmValidators` contains pure validation and formatting rules. Pure functions are easier to test because they do not depend on a widget tree or platform plugin.

## Screen responsibilities and user journeys

### Dashboard and activity

`DashboardScreen` renders three mutually exclusive states: loading skeleton, retryable error, or loaded content. `RefreshIndicator` invokes the same repository refresh method. The balance visibility setting is persisted. The dashboard displays card and identity statuses so the completion of either flow is visible.

`ActivityScreen` uses `ListView.builder`, which lazily constructs visible activity rows. This is preferable to building all 1,000 transaction widgets in one eager `Column`.

### Wallet journey

`CardDetailsScreen` starts with a masked card. `LocalAuthentication.authenticate` requests biometric or device-credential authentication before the detail-reveal state is enabled. A 30-second `Timer` masks the details again. The `WidgetsBindingObserver` hides the revealed state when the app is no longer resumed, protecting app-switcher snapshots.

`WalletScreen` requires acceptance of the displayed terms and collects a six-digit code. `WalletAttemptPolicy` owns the acceptance rule and the three-failure lockout. The brief explicitly says every six-digit code is accepted except `000000`; there is no real SMS/email delivery. A resend countdown is therefore a mock interaction, not a message transport.

The provisioning delay and success/failure screens are local simulation only. The brief explicitly prohibits integrating PassKit or Google Wallet provisioning. The app updates the in-memory dashboard wallet status after success. No full PAN is shown because the brief supplies only the card's last four digits; inventing a full number would be unsafe and inaccurate.

### Identity journey

`DocumentScreen` lets the customer choose a document type and either upload a file or open `DocumentCameraScreen`. The selected bytes are validated for JPG/JPEG/PNG/PDF extension and the 5 MB maximum before persistence.

`DocumentCameraScreen` asks for camera permission only after the customer chooses capture. It initializes a camera adapter, returns the captured bytes to the document screen, and deletes the temporary camera image. Denied and permanently denied states show a fallback message; permanently denied access offers a system-settings action. A device with no usable camera can use file upload.

`EncryptedDocumentVault` is a data-layer service. It generates or retrieves an AES-256-GCM key from platform secure storage, encrypts bytes, and writes nonce + ciphertext + authentication tag to app-private storage. Deletion removes the ciphertext and key. This is a local demonstration, not a production KYC data-retention architecture.

`LivenessSequence` is a deterministic, unit-testable state machine. It shuffles the five requested prompts, advances after explicit user confirmation, and represents pass, forced failure, timeout and retry. `LivenessCameraPreview` is a camera preview only. There is no face detection or machine learning; that is intentional because the brief asks for a mock liveness check. Screen-reader live-region semantics announce the current prompt, and haptics signal successful steps.

`ReviewScreen` shows the document type and completed mock check. Submit changes the local identity state to `In review`, deletes the encrypted document, and opens the confirmation screen. Abandon also deletes the local artefact.

## Shared UI package

`packages/wm_ui/lib/wm_ui.dart` contains the ten requested reusable patterns: primary button, wallet action, amount, status chip, card tile, list row, segmented control, code input, camera frame and step indicator. Shared controls should consume `Theme.of(context)` and the app theme rather than inventing per-screen colours. Review this package when a visual token changes.

## Testing strategy

- Validator tests cover OTP format, USD formatting and document extension/size validation.
- `WalletAttemptPolicy` tests cover accepted codes, the reserved failure code and lockout/reset.
- `LivenessSequence` tests cover all prompts passing, a forced failure, timeout and retry.
- Widget tests exercise the confirmation/gallery/dashboard error paths.
- Golden tests define light and dark component snapshots. Generate baseline PNGs with the exact Flutter stable version used in CI before treating them as passing evidence.

## What to say honestly in the interview

- The dashboard and identity/wallet status are mock local state; there is no backend.
- Wallet provisioning is simulated and no PassKit or Google Wallet API is called.
- Liveness is manually confirmed; no facial analysis occurs.
- Camera preview and document capture are real plugin paths but require device testing.
- Document encryption is implemented in source, but must be tested with an encrypted round-trip and deletion integration test on a device.
- The sample only supplies a masked card identifier; no full card number is fabricated.
- Startup time, 60 fps, WCAG contrast, 200% text scaling and device compatibility must be measured rather than asserted without evidence.

## Before the interview

Run the bootstrap and verification scripts, resolve every analyzer/test failure, build on at least one Android or iOS target, generate golden images, and record the actual device, OS and Flutter version. Then read every screen class and plugin adapter. If you cannot explain a line or dependency, investigate it before submitting.

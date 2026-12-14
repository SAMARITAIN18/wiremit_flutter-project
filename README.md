# Wiremit Mobile — Flutter practical

A Flutter/Dart mobile source project for the supplied Wiremit take-home brief. It contains the dashboard, card details and wallet-add flow, identity document selection, guided liveness simulation, review/submit, a component gallery, light/dark themes, and 1,000 seeded activity rows.

> **Important delivery note:** this is a source-code project, not a signed Android APK or iOS IPA. Android, iOS, Windows, and web runner folders are included. Native builds and real-device behavior still need to be verified with the corresponding platform toolchains. Do not claim device testing or DevTools measurements until you have performed them.

## Run it

1. Install the current Flutter stable SDK and Android Studio (Android SDK + emulator) or Xcode (macOS/iOS simulator).
2. The Android/iOS runner folders and camera permission entries are already included. If regenerating runners, reapply the permission snippets in `platform_setup/` to AndroidManifest.xml and Info.plist.
3. Run:
   ```bash
   flutter create . --platforms=android,ios
   flutter doctor
   flutter pub get
   flutter run
   ```
4. Commit the generated `pubspec.lock` so dependency resolution is reproducible.
5. Run checks:
   ```bash
   dart format .
   flutter analyze
   flutter test --update-goldens
   flutter test
   ```
6. Android: `flutter run -d <android-device-id>`. iOS: `flutter run -d <ios-simulator-id>` on macOS.

## Included flows

### Dashboard
- Bundled `assets/data/dashboard.json` is loaded through `DashboardRepository` and `AssetDashboardRepository` with a simulated 850 ms delay.
- The asset includes Rudo Moyo, USD 1,240.50, Wiremit Visa ending 4417 (08/29), identity and wallet status, and exactly 1,000 deterministic activity records.
- Pull down to refresh. Loading uses skeleton placeholders. A retryable error is available via Settings → Developer options → Simulate dashboard failure.
- Balance visibility and theme preferences persist through the already-required `flutter_secure_storage` package, avoiding an extra preference dependency.
- Activity uses `ListView.builder` for lazy construction.

### Wallet
- Card details are masked by default. “Show details” invokes `local_auth` (biometrics or device credential) and re-masks after 30 seconds.
- The wallet flow displays a platform-dependent Apple Wallet / Google Wallet label, terms acceptance, six-digit code and resend countdown. Any six-digit code except `000000` is accepted. Three invalid submissions lead to the failure screen.
- Provisioning is intentionally mocked; no PassKit, Google Pay, payment network or backend is called. Successful state is reflected in the dashboard and card view.

### Identity
- Document type can be selected, captured through the device camera, or uploaded as JPG, JPEG, PNG or PDF up to 5 MB. Invalid extensions and oversized files are rejected.
- Camera permission is requested only after the customer chooses capture. Denied/permanently denied states are explained, with a system-settings action where appropriate. Camera-unavailable simulators can continue through file upload.
- Document bytes are encrypted with AES-256-GCM before being written to app-private storage. The key is held in `flutter_secure_storage`; the encrypted file and key are deleted on submission or explicit abandonment.
- Liveness is a guided mock with a front-camera preview, randomized manual prompts, a 90-second timeout, screen-reader live-region prompt semantics, haptic success, a retryable failure screen and a developer failure switch. It does not perform face detection or machine learning.
- Submission changes identity status to “In review”. No identity provider, face recognition, or backend is integrated.

## Architecture

App-level state is separated into `lib/app/app_state.dart`. The liveness workflow rules are isolated in `lib/features/identity/domain/liveness_sequence.dart`; camera adapters live under `lib/features/identity/presentation`; encrypted persistence lives in `lib/features/identity/data/encrypted_document_vault.dart`; the OTP lockout policy is isolated in `lib/features/wallet/domain/wallet_attempt_policy.dart`, and shared controls are in the local `packages/wm_ui` package. Most screen widgets and screen widgets are still concentrated in `lib/main.dart`, so a full screen-by-screen extraction remains a maintainability improvement. The isolated domain policies, camera adapters, encrypted vault and shared UI package are the first separation boundaries. The repository intentionally does not fabricate Git commits: create a real commit history using your own Git identity as you work.

- **Feature/UI layer:** screen classes currently live in `lib/main.dart`; identity camera adapters and domain logic are extracted into `lib/features/identity/*`. For a production handoff, continue extracting dashboard, wallet, activity and settings screens into matching feature directories.
- **State management:** Provider exposes `AppState` for app-level demo state, theme preference, debug switches and flow outcomes.
- **Repository pattern:** `DashboardRepository` is the boundary; `AssetDashboardRepository` is its bundled-JSON implementation. A real API implementation can replace it without changing the dashboard's data contract.
- **DTO/domain mapping:** `DashboardData.fromJson` and `ActivityItem.fromJson` map JSON into typed immutable model objects.
- **Shared UI package:** `packages/wm_ui` contains ten reusable patterns: primary button, wallet action, amount, status chip, card tile, list row, segmented control, code input, camera frame and step indicator. The in-app gallery demonstrates them.
- **Shared logic:** `WmValidators` centralizes OTP, currency and document validation; `WalletAttemptPolicy` owns the three-failure lockout rule.

## Design rationale

The palette uses a restrained green as the action colour, neutral surfaces for financial content, and semantic green/amber/red states. Light and dark palettes are centralized in `lib/core/tokens.dart`; the app follows the system theme by default and offers a persisted override. A token-pair WCAG contrast spot-check is recorded in `docs/CONTRAST_AUDIT.md`; this is not a complete accessibility certification. Text sizes follow the brief's display/title/heading/body/caption scale, screen gutters use 20 logical pixels, cards use 12 px corners, inputs use 8 px corners, and primary actions are 52 px high. The UI uses Material's accessible components and minimum-height controls; check actual WCAG contrast and 200% text scaling on devices before submission.

- **Fitts's law:** primary actions are full-width and 52 px high, reducing target acquisition effort.
- **Hick's law:** document choices and wallet decisions are presented in small, explicit steps rather than a large choice list.
- **Progressive disclosure:** full card data is hidden until device authentication succeeds; the wallet code and terms appear only inside the wallet flow.
- **Nielsen visibility of system status:** identity and wallet status chips, progress steps, loading skeletons and error/retry states make system state visible.
- **Trust:** masked card data, local authentication gate, short-lived reveal, clear mock-flow disclosure and a review-before-submit step communicate what is happening.
- **Deliberate wireframe extension:** the “Card added” and “Liveness check failed” screens were designed as focused outcome states, as requested.
- **Form vs function:** the liveness preview uses the front camera when available, but the prompt result is manually confirmed. This preserves the requested mock scope and avoids falsely claiming face recognition.

Reference products to study during final polish: Wise for clear cross-border money movement, Monzo for approachable account controls, and Apple Wallet for focused card presentation and platform conventions. This prototype borrows principles, not their proprietary assets.

## Dependencies

| Package | Purpose | Cost to remove |
|---|---|---|
| provider | App-level reactive state | Replace with inherited state or another state manager; moderate refactor |
| local_auth | Device biometric/passcode gate | Card reveal cannot be securely gated; replace with platform auth |
| file_picker | Pick supported identity document files | Upload flow unavailable; moderate refactor |
| camera | Document capture and front-camera liveness preview adapter | No camera preview/capture; moderate refactor |
| permission_handler | Just-in-time camera permission and denied/permanently-denied handling | Replace with platform permission handling; moderate refactor |
| flutter_secure_storage | Stores the AES-256-GCM document encryption key and persists local theme/balance preferences | No platform-protected key storage or persisted preferences; high security impact |
| cryptography | AES-256-GCM authenticated encryption/decryption | No encrypted document persistence; high security impact |
| path_provider | App-private application-support storage for ciphertext | No app-private encrypted-file location; low refactor |
| wm_ui (local package) | Hand-built reusable component primitives | Components must be duplicated or moved into the app; moderate refactor |

All listed packages are used by the current source. The native wallet provisioning remains intentionally mocked, as required by the brief.

## Debug switches

Open Settings from the dashboard. Enable **Simulate dashboard failure** to display the error/retry state. Enable **Simulate liveness failure** to fail the next liveness prompt. Theme mode, balance visibility, and dashboard debug state are local demo preferences/state.

## Tests and known gaps to close before submission

The source includes validator tests, wallet attempt-policy tests, liveness pass/timeout/fail tests, widget tests for the wallet success screen, component gallery and dashboard error state, and light/dark golden test definitions. The golden tests are explicitly skipped while their baseline PNGs are absent; generate them on the exact Flutter version used for CI (`flutter test --update-goldens`) and commit the resulting files to activate the tests. Camera capture/preview, permission handling and encrypted document storage are implemented in source but still require real Android/iOS device verification. Remaining release gates: licensed Poppins font files must be bundled under `assets/fonts` and declared in `pubspec.yaml`; run 200% text-scaling and screen-reader audits; verify contrast; and review official platform wallet button asset/wording guidance. App-switcher card redaction is implemented in the card screen lifecycle observer.

Startup timing and DevTools observations must be measured on an actual device/emulator. The activity list is lazily built, but no 60 fps or startup-time claim is made until measured.

See [MARKING_MATRIX.md](MARKING_MATRIX.md) for a criterion-by-criterion evidence and remaining-work matrix, [SUBMISSION_RELEASE_CHECKLIST.md](SUBMISSION_RELEASE_CHECKLIST.md) for the final verification gates, and [docs/INTERVIEW_CODE_WALKTHROUGH.md](docs/INTERVIEW_CODE_WALKTHROUGH.md) for a guided explanation of the implementation. Run `python tool/bootstrap_platforms.py` after installing Flutter stable to generate Android/iOS runners and apply camera permission descriptions.

## Assumptions

- Since there is no backend, wallet provisioning, OTP delivery and identity review are simulated locally.
- The sample customer and transaction data are synthetic and contain no real card number or identity document.
- The app uses device locale-independent USD formatting for the supplied example.
- The native build target is Android or iOS; Flutter web/desktop is not the submission target.

## Before publishing your public repository

Create a public GitHub/GitLab/Bitbucket repository, commit the work in small meaningful increments, run the checks on Flutter stable, fill in actual tested device details and DevTools observations, close the known gaps above, and inspect every file yourself. The practical says the interview will assess your ability to explain the code; use `docs/CODE_WALKTHROUGH.md` as a study aid and be prepared to explain each design decision in your own words.


## Identity document privacy and camera implementation

The document flow requests camera permission only after the customer chooses **Capture with camera** and has already seen the capture tips. `DocumentCameraScreen` handles denied and permanently denied permission states, offers the operating-system settings route where applicable, and falls back to upload when a camera is absent or unavailable. The upload path accepts JPG, JPEG, PNG and PDF files up to 5 MB.

`EncryptedDocumentVault` encrypts document bytes with AES-256-GCM before writing them to the application-support directory. The AES key is stored using `flutter_secure_storage`; the file contains only nonce, ciphertext and authentication tag. The encrypted file and key are deleted after submission or when the customer explicitly abandons the flow. This is a local demonstration: no identity data is transmitted to a backend. A production system would additionally require platform security review, key lifecycle policy, forensic deletion assessment and server-side identity-provider integration.

Camera configuration is included in `platform_setup/ANDROID_MANIFEST_SNIPPET.xml` and `platform_setup/IOS_INFO_PLIST_SNIPPET.xml`. Apply those entries to the generated platform runners. To generate runners from a fresh checkout, run `flutter create . --platforms=android,ios`, then apply the permission snippets.

## Quality gates and known verification limits

The CI workflow runs dependency resolution, formatting, analysis and tests on pushes and pull requests. Run `flutter test --update-goldens` once on the target Flutter stable version to create the component golden baselines, then commit those PNGs. The repository contains golden test definitions, but golden image baselines must be generated on the same Flutter version used for final verification.

No Android/iOS device build, Flutter analyzer run, test run, accessibility audit, contrast measurement, DevTools profile or startup-time measurement is claimed from this authoring environment. Record the actual device/emulator model, OS, Flutter version, startup measurement and DevTools observation after running the app locally. Do not invent these results in the interview or README.

# Practical marking matrix — evidence and remaining verification

This matrix is intentionally evidence-based. A checked source-code item is not a claim that a native device test has passed.

| Brief section | Weight | Evidence in this repository | Status before submission |
|---|---:|---|---|
| Design language and eight screens | 20 | Dashboard, card, wallet confirm, card added, document, liveness, review, submitted; light/dark themes; persisted theme and balance settings; skeleton/error states | Partial: Poppins font files are not bundled; 200% text scaling, 360 px layouts, semantic audit and WCAG contrast need device verification. |
| Reusable component package | 15 | Local `wm_ui` package now includes primary button, wallet action, amount, status, card tile, list row, segmented control, code input, camera frame and step indicator; gallery shows examples | Partial: gallery demonstrates the component set but is not an exhaustive state-by-state light/dark catalogue; golden baselines must be generated and committed. |
| Wallet flow | 15 | Mock wallet confirmation, terms, OTP rule (any six digits except `000000`), resend timer, progress, success, three-attempt failure, ineligible debug path; app lifecycle redaction | Partial: native platform wallet branding/button specifications need review; demo data only supplies last four digits, so no full PAN is fabricated or revealed; eligibility failure is a debug simulation. |
| Identity and liveness | 20 | Document type selection and file validation; randomized guided liveness prompts; timeout, pass/fail/retry state machine and haptics | Partial: document capture uses the camera adapter or file upload; camera permission denial/permanent denial and settings fallback are handled; documents are AES-256-GCM encrypted with a secure-storage key and deleted on submission/abandonment. Liveness has a front-camera preview with simulator fallback, randomized manual prompts, live-region prompt semantics, timeout, haptics and retry. No face detection is performed, as the brief explicitly asks for a mock. Verify camera lifecycle and accessibility on real devices. |
| Dashboard, data and performance | 10 | Bundled JSON via repository, DTO/domain model parsing, simulated delay/failure, retry, pull-to-refresh, remembered balance visibility, status updates, lazy 1,000-row activity list | Partial: startup time and frame performance must be measured on an actual device with DevTools; no 60 fps claim is made. |
| Tests and dependencies | 10 | Validator tests, liveness sequence pass/fail/timeout tests, widget tests for success/gallery/dashboard error, CI workflow | Partial: liveness, validator and widget tests are present; light/dark golden test definitions are present but baseline images must be generated on the chosen Flutter stable version. Run analyzer/tests, commit pubspec.lock and verify dependency table. |
| UX rationale | 10 | README documents Fitts, Hick, progressive disclosure, system status, trust, palette rationale and trade-offs | Partial: replace aspirations with your own final device observations and verify contrast values. |

## Honest delivery gate

The screen implementations still live mostly in `lib/main.dart`; the liveness rules, document camera adapters, encrypted vault and shared components have been separated, but most screen widgets remain in main.dart and a full feature-by-feature extraction is still required to reach the maintainability standard implied by the brief. No artificial Git history has been generated: create real, incremental commits under your own Git identity.

The environment used for this source revision does not have Flutter or Dart installed. Consequently `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, Android build and iOS build have **not** been run here. The archive is an improved source candidate, not a verified APK/IPA. Do not submit it until the commands in README pass on a machine with Flutter stable and you have completed the remaining rows above.


The document camera and liveness camera are adapters only. The liveness prompts are manual confirmations, not biometric inference. Platform runners must be generated and permission snippets applied as described in README.


## Final unresolved submission gates

- Poppins font files are not bundled in this archive; this is an explicit design-language requirement and must be closed before submission.
- The screen layer remains concentrated in `lib/main.dart`; identity domain, camera adapters, encrypted storage and shared UI have been separated, but dashboard/wallet/activity/settings screen extraction is still needed for the strongest maintainability score.
- No `pubspec.lock` or generated Android/iOS runner directories are included because Flutter/Dart are unavailable in the build environment. Generate runners, resolve dependencies and commit the lockfile locally.
- Golden test definitions exist, but golden PNG baselines need generation and commit on the target Flutter stable version.
- This archive has not been compiled, analyzed or tested with Flutter. Treat all platform/plugin integration as source-level implementation pending device verification.

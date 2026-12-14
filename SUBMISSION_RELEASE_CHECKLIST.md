# Submission release checklist

This checklist separates implemented source from checks that require a Flutter SDK or physical/simulated device. Do not mark a box complete until you have performed it.

## Source and environment
- [ ] Install current Flutter stable and record `flutter --version`.
- [ ] Run `flutter create . --platforms=android,ios`.
- [ ] Apply `platform_setup/ANDROID_MANIFEST_SNIPPET.xml` to the Android manifest.
- [ ] Apply `platform_setup/IOS_INFO_PLIST_SNIPPET.xml` to iOS `Info.plist`.
- [ ] Add licensed Poppins font files to `assets/fonts/`, declare all font weights in `pubspec.yaml`, and verify fallback is not being used.
- [ ] Run `flutter pub get` and commit `pubspec.lock`.
- [ ] Run `dart format .` and `flutter analyze --fatal-infos`.

## Tests
- [ ] Run `flutter test`.
- [ ] Generate and commit golden baselines with `flutter test --update-goldens`; rerun `flutter test` without the update flag.
- [ ] Verify dashboard failure/retry, wallet success, three invalid OTP attempts, card-ineligible state, document upload/capture, camera denied/permanently denied, liveness pass/timeout/failure/retry, submit and abandon/delete.
- [ ] Verify AES-GCM decrypt round-trip in a device/integration test and verify that file and secure-storage key are absent after submit/abandon.

## Device UX and accessibility
- [ ] Test Android and/or iOS target build (`flutter build apk` / `flutter build ios`).
- [ ] Test a 360 logical-pixel wide device and a large phone.
- [ ] Set OS text scaling to 200%; check every screen for clipping/overlap.
- [ ] Test screen reader navigation and confirm every liveness prompt is announced.
- [ ] Test camera unavailable, denied and permanently denied flows.
- [ ] Background the app while card details are revealed; verify immediate masking in the app switcher.
- [ ] Verify WCAG AA contrast for all text/background pairs in both themes.
- [ ] Review Apple Wallet and Google Wallet button assets/wording against their current platform guidance.

## Performance and interview readiness
- [ ] Measure cold startup time on a named device; record device, OS, Flutter version and method in README.
- [ ] Profile the 1,000-row activity list in Flutter DevTools; record one observed bottleneck and the change made.
- [ ] Run the app in light and dark mode and demonstrate both flows A and B.
- [ ] Create meaningful incremental Git commits under your own identity; do not fabricate history.
- [ ] Read `docs/CODE_WALKTHROUGH.md`, `DECISIONS.md` and `AI_USAGE.md`; be able to explain every class and dependency.
- [ ] Replace all remaining release-gate notes in `README.md` with actual test evidence.

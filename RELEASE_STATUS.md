# Release status — read before submission

**Artifact type:** Flutter source release candidate. It is not an APK or IPA.

## Source-level work included

- Required dashboard, wallet and identity mock journeys.
- 1,000 seeded dashboard activity records.
- Central light/dark theme tokens and reusable local `wm_ui` package.
- Repository boundary and typed dashboard models.
- Local authentication gate and 30-second card reveal masking, including app lifecycle redaction.
- Mock wallet OTP rule and three-attempt lockout.
- Document camera/file-picker adapters, camera permission fallback, AES-256-GCM encrypted local document vault and stale-file cleanup.
- Mock liveness sequence with randomized prompts, timeout, failure, retry, screen-reader live-region and haptics.
- Unit/widget/golden test definitions and CI workflow.
- Architecture, AI disclosure, decisions log, marking matrix and interview walkthrough.

## Hard gates still open

1. **Poppins font files are not included.** The practical explicitly requires bundled Poppins. Add licensed TTF files and declare weights in `pubspec.yaml`.
2. **Flutter SDK was unavailable in the authoring environment.** No dependency resolution, formatting, analyzer, tests or native build has been executed here.
3. **Android/iOS runners and `pubspec.lock` are not included.** Run `python tool/bootstrap_platforms.py` on a machine with Flutter stable; commit generated platform files and lockfile.
4. **Golden baselines are not included.** The golden tests skip until baselines exist. Generate with `flutter test --update-goldens`, commit the images and rerun tests.
5. **The screen layer remains mostly in `lib/main.dart`.** App state, repository, liveness policy, wallet policy, encrypted vault, camera adapters and shared UI have separation boundaries, but full per-screen extraction and Dart formatting should be completed before a high-maintainability submission.
6. **No device verification is claimed.** Test camera permission states, AES-GCM round-trip/deletion, 200% text scaling, 360 px and large screens, screen reader, reduce motion, app-switcher masking, WCAG contrast, startup and DevTools performance on a real target.
7. **Wallet button appearance needs platform review.** The brief requires the correct Apple/Google wording and platform conventions while keeping provisioning mocked. Verify the current official platform guidance before submission.

## Verification performed for this archive

- ZIP archive integrity checked successfully.
- YAML files parsed successfully.
- Dashboard JSON parsed and contains exactly 1,000 activity records.
- All relative Dart imports resolve to existing files.
- No Flutter/Dart compiler or runtime result is claimed.

This file is deliberately explicit so the candidate does not accidentally represent source inspection as a successful native build or device test.

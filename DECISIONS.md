# Engineering decisions log

- 10 Dec 2026 — Chose Provider for a small, explicit app-level state model; it keeps screens reactive without introducing a large state framework.
- 10 Dec 2026 — Used a repository interface over a bundled JSON asset and an intentional delay so loading, refresh and failure states are deterministic without a backend.
- 10 Dec 2026 — Seeded 1,000 stable activity rows in the asset rather than generating random rows at runtime; the list can be lazily built and repeatably tested.
- 10 Dec 2026 — Wallet provisioning is a local simulation only. A six-digit code is accepted except 000000; three invalid attempts terminate the attempt.
- 10 Dec 2026 — Liveness is a guided interaction simulation, not biometric recognition. Randomized prompt order and an explicit failure switch make the expected paths demonstrable.
- 10 Dec 2026 — Document uploads are held in memory by the picker flow; this prototype does not persist document bytes. That avoids writing unencrypted identity material to disk.
- 10 Dec 2026 — Added a dedicated wm_ui package so shared visual primitives can evolve independently from feature screens.

## 2026-12-13 — review and quality pass
- Extracted the liveness prompt ordering and pass/fail/timeout/retry rules into a dedicated domain state machine so they can be tested independently from widgets.
- Expanded the local `wm_ui` package to cover all ten component categories named in the practical and surfaced examples in the component gallery.
- Added app-lifecycle redaction for the card screen and replaced inert card-control switches with actual local state. Kept the supplied card number masked because the brief only supplies the last four digits; no complete PAN is invented.
- Added a card-ineligible developer scenario, improved OTP resend feedback, tightened document validation to reject empty files, and removed the unused SVG dependency.
- Added liveness pass/fail/timeout unit tests and widget coverage for the gallery and dashboard error state. A light/dark golden, real camera flow, secure encrypted persistence, Poppins font bundling and native device verification remain open work.

- 13 Dec 2026 — Added a camera capture adapter with just-in-time permission request and a graceful upload fallback for simulators or denied camera access.
- 13 Dec 2026 — Added AES-256-GCM local document encryption with the key stored in platform secure storage; ciphertext is removed on submission or explicit abandonment.
- 13 Dec 2026 — Kept camera capture separate from persistence so the presentation layer returns bytes and the vault owns encryption and deletion.
- 13 Dec 2026 — Added strict lint configuration and CI checks for formatting, analysis and tests. Device verification and golden baseline generation remain explicit release gates.
- 13 Dec 2026 — Moved the wallet OTP acceptance/three-attempt lockout rule into a small domain policy and added focused unit tests so the screen does not own the business rule.
- 13 Dec 2026 — Camera capture deletes the camera plugin's temporary image immediately after reading it; only the encrypted vault persists the selected document.

- 2026-12-13 — Removed `shared_preferences`; persisted the theme and balance-visibility choices with the already-required `flutter_secure_storage` package to reduce dependency count and keep preferences within the permitted low-level storage primitive set.
- 2026-12-13 — Added startup cleanup for an encrypted identity document left behind by an interrupted verification flow; the demo should not retain an abandoned document across process restarts.
- 2026-12-13 — Added a platform bootstrap script and an interview-focused code walkthrough. Native runners, font binaries, golden baselines and device measurements remain explicit local release gates because this environment has no Flutter SDK or licensed Poppins asset.

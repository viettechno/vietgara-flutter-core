# Changelog

Versions are git tags (`vX.Y.Z`), following semantic versioning. Apps pin one in their `pubspec.yaml`; see the README.

## v0.19.0 — 2026-12-20

Booking Resources (Release 14.3); needs vietgara-proto v1.42.0 and backend v1.47.0.

- `errorText` translates `BAY_IN_USE` (deactivating a bay, or changing its type, while it has future bookings), `BOOKING_BAY_CONFLICT` and `BOOKING_TECHNICIAN_CONFLICT` (the bay or the technician is already booked over that time): strings `errorBayInUse`, `errorBookingBayConflict`, `errorBookingTechnicianConflict`.

## v0.18.0 — 2026-12-18

Closing Release 14.2; the reason comes from backend v1.46.2.

- `errorText` translates `VEHICLE_INACTIVE` (booking or converting with a deactivated vehicle): string `errorVehicleInactive`.

## v0.17.0 — 2026-12-17

Booking Lifecycle, staff side (Release 14.2); needs vietgara-proto v1.40.0 and backend v1.46.0.

- `errorText` translates `BOOKING_ALREADY_CONVERTED` (a second convert of a booking): string `errorBookingAlreadyConverted`.

## v0.16.0 — 2026-12-11

Customer Booking, staff side (Release 14.1); needs vietgara-proto v1.39.0 and backend v1.45.0.

- `errorText` translates `CUSTOMER_INACTIVE` (confirming a booking whose customer is deactivated): string `errorCustomerInactive`.

## v0.15.0 — 2026-12-04

Booking Foundation (Release 14.0); needs vietgara-proto v1.35.0 and backend v1.42.0.

- `PlanFeature.booking` (`FEATURE_BOOKING`) with its label: "Booking" (EN), "Đặt lịch" (VI), so the plan form of the admin app and the owner app's upgrade hint name it. Strings: `featureBooking`.
- `errorText` translates `BOOKING_SLOT_FULL`, `BOOKING_INVALID_TRANSITION`, `CUSTOMER_EMAIL_EXISTS` and `JOB_INACTIVE` (strings `errorBookingSlotFull`, `errorBookingInvalidTransition`, `errorCustomerEmailExists`, `errorJobInactive`).

## v0.14.0 — 2026-12-02

Plan features (Release 12.1, FR-LIC-11, UI Design Spec 3.12); needs vietgara-proto v1.33.0 and backend v1.39.0.

- `PlanFeature` (the codes `FEATURE_INVENTORY`, `FEATURE_RECEIVABLES`, `FEATURE_REPORTS` and `PlanFeature.label`, which falls back to the code), `PlanFeatures` (the included features of `GET /api/v1/garages/{garageId}/entitlements`, with `includes`) and `hasFeatureProvider`.
- `planFeaturesProvider` and `changePlanActionProvider` are overridden by each app, which owns the garage context: the first with the selected garage's features (null while unknown, locked or failed: nothing is hidden then), the second with the owner's "Change plan" action (null for staff).
- `FeatureGate(feature, child, hint)` for a route or a section, and `UpgradeHint`: "This feature is not included in your plan." with a **Change plan** button for the owner, "Ask the garage owner to change the plan." and no button for staff.
- `ErrorView` (so `AsyncBody`) shows the `UpgradeHint` for `402 FEATURE_NOT_IN_PLAN`; `errorText` translates the code. This replaces the owner app's own string.
- `ApiClient.onLicenseError` is called with every `FEATURE_NOT_IN_PLAN`, `SUBSCRIPTION_*`, `PLAN_LIMIT_REACHED` and `PLAN_NOT_AVAILABLE` answer (`ApiException.isLicenseError`), so an app can reload the entitlements.
- Strings (EN/VI): `errorFeatureNotInPlan`, `featureAskOwner`, `actionChangePlan`, `featureInventory`, `featureReceivables`, `featureReports`.

## v0.13.1 — 2026-11-29

- `HelpButton` on a screen pushed with `Navigator` (a `MaterialPageRoute`, not a GoRouter page) no longer freezes the app: `GoRouterState.of` loops forever there inside a `StatefulShellRoute` branch (go_router 18.1.4). The button no longer uses it: on tap it reads the router's configuration (the screen on top of a `context.push`, else the router's location), so such a screen opens the guide page of the location under it.

## v0.13.0 — 2026-11-29

- `HelpButton` opens the page of the user guide (`AppConfig.helpBaseUrl`, help.vietgara.vn) that matches the current screen, from the app's `helpPagesProvider` list of `(route pattern, guide page)`; the first match wins and anything else opens the guide home. `helpUri` does the matching; `helpLauncherProvider` opens the browser (overridable in tests). New dependency `url_launcher`. `AccountPage` and `InvitationsPage` have the button.

## v0.12.0 — 2026-11-26

- `ApiClient.bytes` takes an optional JSON `body`, for the thermal and label prints of Release 13.0 (`POST …/escpos:print`, `POST …/part-labels:print`).

## v0.11.2 — 2026-11-12

- `ForgotPasswordPage` asks for the new password twice, as the web consoles do; the repeat is checked in the app and never sent. Tests that fill the reset form need the second field (`Repeat password`).

## v0.11.1 — 2026-11-12

Flutter 3.50 deprecates `package:flutter/material.dart`, which fails `flutter analyze` in CI. No behavior change.

- Every Material import is now `package:material_ui/material_ui.dart` (new dependency `material_ui: ^1.11.0`, which works from Flutter 3.47). The tests declare `...GlobalMaterialLocalizations.delegates` (the singular delegates no longer declare Cupertino). Apps that import Material themselves should migrate the same way; they can keep using this package meanwhile.

## v0.11.0 — 2026-11-11

Change password and a repeat on sign-up (FR-IAM-13, FR-IAM-01); needs vietgara-proto v1.26.0 and backend v1.31.0 for the first.

- `AccountPage` shows a `PasswordSection` above the Security section (hidden with `showSecurity: false`, and for a user with no password): a **Change password** sheet with the current password, the new one and its repeat. The answer is a new session, adopted at once, since every other one is revoked. `AuthRepository.changePassword`.
- `RegisterPage` asks for the password twice; the repeat is checked in the app and never sent. `Validators.sameAs` and the strings `fieldCurrentPassword`, `fieldConfirmPassword`, `validationPasswordMismatch` and `password*` (vi/en).
- Tests of the account page that look for the Security or Google card use a tall view, because the new card pushes them below the fold.

## v0.9.0 — 2026-11-04

The product moves to its own domain, `vietgara.vn` (vietgara-docs ADR-017). No API change.

- `AppConfig.supportEmail` is `support@vietgara.vn`, which forwards to the company mailbox. Set that forward up before an app with this version reaches users; until then `support@viettechno.com` is the mailbox that works.
- `AppConfig.apiBaseUrl` documents the API hosts: `api-staging.vietgara.vn` and `api.vietgara.vn`. The old `vietgara-api[-staging].viettechno.com` hosts are only kept on staging while the test builds are replaced.

## v0.10.2 — 2026-11-09

- The `PLAN_HAS_SUBSCRIBERS` text says that the price, billing cycle, limits and features of a plan with subscribers are locked and a new plan is needed (it named only the billing cycle).

## v0.10.1 — 2026-11-09

- `errorText` translates `PLAN_HAS_SUBSCRIBERS` (a plan's billing cycle cannot change while it has subscribers) and `CREDIT_EXPIRED` (the credit of a quote lapsed before the payment was approved), in English and Vietnamese. Apps need this version to show them; without it they show the generic error.

## v0.10.0 — 2026-11-07

- **The VietGara logo.** `VgLogo` (stacked lockup, or `mark: true` for the glyph alone; light and dark files follow the theme) replaces the blue `VG` square on the signed-out screens, and the splash page shows it above the progress indicator. The images are package assets under `assets/brand/` (derived from the masters in vietgara-web-ui `brand/`). Apps need nothing else: the assets are read through the package.
- **Link and unlink a Google account (FR-IAM-06, Release 10.3)**, needs vietgara-proto v1.20.0 and a backend with `GOOGLE_MOBILE_CLIENT_IDS`:
  - `AccountPage` shows a `GoogleSection` next to the Security section (hidden with `showSecurity: false`): status, link (password, then the Google picker) and unlink (password; the answer is the new session, since every other is revoked). A user with no password (Google only) sees the status and no action; a build without Google client IDs says so.
  - `GoogleIdTokenSource`, `GoogleConfig`, `GoogleSignInError` and `googleIdTokenSourceProvider` move here from the customer app (new dependency `google_sign_in`); the source gains `configured`. Apps that kept their own copy must remove it.
  - `GoogleLinkRepository` (`link`, `unlink`), `SessionController.setUser` and `adoptSession`, `User.googleLinked` and `User.hasPassword`; `errorText` translates `PASSWORD_INCORRECT`, `NO_PASSWORD`, `GOOGLE_*` and `GoogleSignInError`; new vi/en strings.
  - Test support: `pumpCoreApp(extraOverrides:)`.
- `ApiClient.bytes` takes a `method` (default `GET`), so the print endpoints, which answer the PDF to a `POST` (FR-DOC-05, Release 10.0), can be read as bytes.
- E-mail verification and password-reset OTP screens remind users to check their spam or junk folder (vi/en).
- **Optional two-step verification (MFA, FR-IAM-09, Release 6.1)**, never enforced. Needs vietgara-proto v1.11.0 and a backend with `MFA_ENCRYPTION_KEY`:
  - Sign-in: `LoginPage` asks for the authenticator code, or a recovery code, when the API answers `mfaRequired` (new `MfaChallengePage`, shown inside the login page, so apps register no new route).
  - Account: `AccountPage` shows a `SecuritySection` (turn on with a QR code and key, recovery codes shown once, new recovery codes, turn off); `AccountPage(showSecurity: false)` hides it.
  - API: `AuthRepository.login` returns a `SignInResult` (`SignedIn` or `MfaRequired`) and `verifyMfaChallenge` completes it; `SessionController.signIn` returns the `MfaChallenge?` to finish with `verifyMfa`, and `setMfaEnabled` keeps the user current; `MfaRepository` and `mfaStatusProvider` serve the Security section; `User.mfaEnabled`.
  - `errorText` translates the `MFA_*` codes; new vi/en strings; new dependency `qr_flutter` (the QR code is drawn on the device).

## v0.5.0 — 2026-10-10

- Breaking API rename: `Account` and `Session.account` are now `User` and `Session.user`, matching proto v1.6.0. Apps must update their model references and consume the `user` field in session responses.
- Auth copy now avoids using “account” for the person signing in; the profile page remains “My account”.

## v0.4.0 — 2026-10-07

Design System v2 on mobile (`vietgara-docs/docs/en/02-Design/v2/03_Design_System.md`, section 9). **Visual breaking change for all four apps**: bump together.

- `buildTheme` is rebuilt on the v2 tokens: Gara Blue `#1F66B3`, slate neutrals, light and dark, Be Vietnam Pro (bundled), radius 4/8/12/16, hairline cards instead of shadows, component themes for buttons, inputs, chips, dialogs, sheets, navigation bar, snack bars and tabs. `brandColor` is now `#1F66B3`.
- `VgColors` theme extension (`context.vg`): surface/border roles, subtle success/warning/info/destructive roles, license plate colors. `VgRadius` constants. Contrast is covered by `test/theme_test.dart`.
- New widgets: `PlateChip`, `Skeleton`, `SkeletonList`, `VgIllustration`.
- `StatusChip` uses the status roles and an icon per tone (never color alone). `MessageView` shows a spot illustration (its `icon` is kept for call sites and ignored); `ErrorView` uses the warning illustration. `AsyncBody` and `PagedListView` show skeleton rows while loading. `SectionCard` is a hairline panel. `FormSheet` shows its error in an error container.
- Sign-in screens show the VG brand mark.
- Fonts: Be Vietnam Pro and JetBrains Mono (SIL OFL, licenses in `assets/fonts/`).

## v0.3.1 — unreleased

- `AppConfig.supportEmail` is `support@viettechno.com`; `support@vietgara.vn` was on a domain we do not own.
- `AppConfig.apiBaseUrl` documents the API hosts: `vietgara-api-staging.viettechno.com` and `vietgara-api.viettechno.com`.

## v0.3.0 — 2026-10-06

- `ApiClient.postIdempotent` sends an `Idempotency-Key` with a POST, which the API requires to create a settlement or record a payment (API Specification §1.1). The key is kept when the request is retried after a token refresh.
- `newIdempotencyKey()`: a random key for one user action.
- `errorText` translates `IDEMPOTENCY_KEY_REUSED` (vi/en).

## v0.2.0 — unreleased

- **Staff invitations** (FR-TEN-03), shared by the owner and technician apps:
  - `Invitation`, `InvitationsRepository` (pending list, accept, decline) and `pendingInvitationsProvider`;
  - `InvitationTile` and `InvitationsPage`, each with an `onAccepted` callback, so the app reloads its own state, such as its garages.
- Their vi/en strings in `CoreLocalizations`.

## v0.1.0 — 2026-10-05

First version, extracted from `vietgara-owner-app` and `vietgara-admin-app`, where the code was duplicated.

- **REST client** (`ApiClient`):
  - bearer authentication, with one refresh-token rotation shared by concurrent 401 answers;
  - `Accept-Language`;
  - error answers as `ApiException` carrying the stable error code;
  - file downloads.
- `ResultPage`, the proto3 JSON readers, and `TokenStore` (Keychain/Keystore through `flutter_secure_storage`).
- **Session:**
  - `SessionController` (restore, sign in, register, verify the e-mail, update the profile, change the language, sign out), `AuthRepository`, and `Account`, which has value equality and `platformAdmin`.
  - Sign-in screens at `AuthRoutes`: splash, login (sign-up link optional), register, forgot password, verify e-mail.
  - `AccountPage` (profile; language and sign-out with `showSettings`), `LanguageTile`, `SignOutTile`.
- **Shared widgets:**
  - `MessageView`, `ErrorView`, `AsyncBody`, `InfoRow`, `SectionCard`, `StatusChip`, `BusyButton`, `confirm`;
  - `PagedListView` with item keys, `SearchField`, `FormSheet`;
  - `shareOrigin` for the iPad share popover.
- `formatMoney`, `formatDate`, `formatQuantity`, `Validators`, `errorText` (every backend error code), `buildTheme`, `LocaleController`, `AppConfig` (`API_BASE_URL`), and the providers wiring them.
- `CoreLocalizations`: Vietnamese/English strings for all of the above.
- `package:vietgara_core/testing.dart`: `FakeApi`, `FakeResponse`, `decodeBody` and `overridesFor`, for the apps' widget tests.

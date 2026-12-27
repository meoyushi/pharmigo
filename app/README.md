# PharmiGo Flutter frontend

The app is a responsive Flutter frontend for the PharmiGo pilot. It currently
supports patient, pharmacist, and admin demo flows. Rider workflows are still
out of scope (phase 2).

## Demo mode vs live mode

`DEMO_MODE` is **on by default for `flutter run` and `flutter test`**, and
**off by default for release builds** (`flutter build web --release`). This
stops a production deploy from ever accepting the fake OTP `123456`.
To deploy a public demo on purpose, build with:

```powershell
flutter build web --release --dart-define=DEMO_MODE=true
```

## Run the demo

From this directory:

```powershell
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=true
```

Demo sign-in accepts any valid 10-digit Indian mobile number and OTP `123456`.
The last digit selects a demo role:

- `0` — admin
- `2` — pharmacist
- Any other digit — patient

Patient order creation, prescription preview, sample pharmacy quotes, payment,
and order tracking use local in-memory sample data. The delivery map shows a
simulated route and position using demo coordinates, not live rider GPS. To
exercise a pharmacy, sign in with a number ending in `2`, use
**Demo: mark as approved**, and open
**Active orders** after completing a patient order. Admin management actions
also use in-memory sample data.

## Current integration boundary

There is no backend service in this workspace. The UI and navigation can be
tested in demo mode, but demo actions do not create real orders, upload files,
charge a payment method, or notify a pharmacy.

The shared API client is used for the authenticated `GET /me` lookup when
demo mode is disabled. Patient orders, pharmacy workflows, admin operations,
and payment verification are not yet wired to live repositories; they remain
local demo flows.

Firebase options are not configured. For a live environment, configure Firebase
and implement/deploy the backend API contract described in
[`../pharmigo-flutter.mdc`](../pharmigo-flutter.mdc). Then provide
`API_BASE_URL` and `DEMO_MODE=false` as Dart defines. Live prescriptions,
payments, maps, push notifications, and rider workflows still require their
respective backend/platform integrations and credentials.

## Verify

```powershell
flutter analyze
flutter test
flutter build web --release --dart-define=DEMO_MODE=true
```

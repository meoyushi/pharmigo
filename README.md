# PharmiGo

PharmiGo is a responsive Flutter prototype for hyperlocal medicine delivery to hospital patients, connecting patients, local pharmacies, and platform admins.

> **Demo-only prototype**: This workspace contains the Flutter frontend in [`app/`](app/). There is no backend service; all orders, quotes, payments, and admin actions run on in-memory sample data when `DEMO_MODE=true`.

## Features

### Patient Flow
- **OTP Sign-in**: Phone number + 6-digit OTP login with quick-fill demo role chips (`Patient`, `Pharmacy`, `Admin`) in demo mode.
- **Patient Home**: Order summary counters (`Active`, `Delivered`, `Total`), quick start CTA, and recent orders list with status chips.
- **Create Order**: Select a hospital, enter ward/bed delivery spot, attach a prescription photo (or use the demo sample prescription), and submit.
- **Quotes & Payment**: Compare pharmacy quotes sorted by **Cheapest** or **Fastest**, confirm a quote, and complete demo payment.
- **Order Tracking & History**: View the 6-digit Delivery OTP, live 4-step progress bar (`Payment confirmed` → `Packed` → `Out for delivery` → `Delivered`), demo step-advancement / order cancellation, and filterable order history (`All`, `Active`, `Delivered`).

### Pharmacy Flow
- **Onboarding & Approval**: Complete pharmacy registration form (shop details, drug licence, coordinates, opening hours, licence photo) or use **Demo: mark as approved** in demo mode.
- **Pharmacy Inbox**: Online/offline availability toggle, summary counters (`Open requests`, `Active orders`), and incoming prescription requests.
- **Quote Builder**: Responsive split-pane layout on desktop (single column on mobile) to add medicine line items, quantities, unit prices, stock toggles, and ETA, saving quotes directly to the order.
- **Active Orders**: Progress paid orders through `Mark packed`, `Out for delivery`, and `Enter delivery OTP` handover verification.

### Admin Portal
- Responsive `NavigationRail` (desktop) / `NavigationBar` (mobile) across 5 sections:
  - **Pharmacies**: Approve or reject pending pharmacy applications (with rejection reason).
  - **Orders**: Filter by status or patient phone and assign riders.
  - **Payments**: View captured payments and issue demo refunds.
  - **Users**: Update user roles (`patient`, `pharmacist`, `rider`, `admin`).
  - **Audit log**: Session activity log of admin actions.

### Rider (Phase 2)
- Placeholder screen noting that rider delivery workflows are planned for Phase 2.

## Demo Sign-In

In demo mode, any valid 10-digit Indian mobile number (`^[6-9][0-9]{9}$`) and OTP `123456` will sign in. The last digit selects the role:

| Last digit | Role | Landing route |
| :--- | :--- | :--- |
| `0` | Admin | `/admin` |
| `2` | Pharmacist | `/pharmacy` |
| Any other digit | Patient | `/patient` |

## Getting Started

Run from the `app/` directory:

```bash
cd app
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=true
```

## Build & Deploy

`DEMO_MODE` is **on by default** for `flutter run` and `flutter test`, and **off by default** for release builds (`flutter build web --release`) so a production build never accepts the demo OTP `123456`.

To deploy a public demo on purpose, build with:

```bash
cd app
flutter build web --release --dart-define=DEMO_MODE=true
```

An SPA rewrite configuration for Vercel is included at [`app/vercel.json`](app/vercel.json).

## Verification

```bash
cd app
flutter analyze
flutter test
```

## Project Structure

```text
app/
├── lib/
│   ├── core/          # Config, GoRouter, Material 3 theme, Dio API client
│   ├── features/
│   │   ├── admin/     # Admin portal (pharmacies, orders, payments, users, audit)
│   │   ├── auth/      # Phone login, OTP verification, AuthController
│   │   ├── patient/   # Patient home, create order, order tracking, history
│   │   ├── pharmacy/  # Pharmacy inbox, registration, quote builder, active orders
│   │   └── rider/     # Phase 2 placeholder
│   ├── shared/        # Models, currency formatting (paise/INR), StatusChip
│   └── main.dart      # App entry point and Demo mode banner
└── test/              # Unit and widget tests
```

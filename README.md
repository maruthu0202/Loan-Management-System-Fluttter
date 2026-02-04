## NovaLoan – Loan Management App (Flutter)

NovaLoan is a **modern, production-ready loan management UI** built with **Flutter**, designed for both **Customer** and **Admin** roles with a clean fintech design system.

### Tech stack

- **Flutter** (Material 3, Cupertino-friendly)
- **Dart**
- **flutter_riverpod** – state management
- **go_router** – navigation
- **fl_chart** – analytics charts

### Architecture

- **Feature-first** folder structure under `lib/src`
- Layers:
  - `core` – routing, theming, shared widgets
  - `features/auth` – splash, login, registration (with OTP UI)
  - `features/customer` – dashboard, loans, EMI payment, profile
  - `features/admin` – admin dashboard, customer management, approvals, EMI monitoring, reports
- Ready for REST/Firebase/Spring Boot by adding:
  - DTOs and repositories in `data/`
  - Use-cases and entities in `domain/`

### Key UX features

- **Customer module**
  - Splash, login, registration, OTP bottom sheet
  - Dashboard with KPI cards, EMI progress, quick actions, animated counters
  - Loan list with expandable loan details, EMI schedule, PDF download hook
  - EMI payment flow with UPI/Card/Net banking sheet and success receipt sheet
  - Profile & settings with KYC status, 2FA toggle, notification preferences and theme toggle

- **Admin module**
  - Dashboard with KPI cards and charts (loan growth, EMI collections)
  - Customer management with searchable list and detail sheet (KYC actions)
  - Loan approval list with action icons and document preview hook
  - EMI monitoring with color-coded status chips and export hook
  - Reports screen with filters and downloadable report hooks

### Running the app

1. Ensure Flutter (latest stable) is installed and `flutter doctor` is clean.
2. From the project root:

   ```bash
   flutter pub get
   flutter run
   ```

3. Use the **"Admin login" switch** on the login screen to switch between **Customer** and **Admin** shells.

### Backend integration

- Replace mock data collections in feature screens with calls to your **repository layer**.
- Recommended structure to extend:
  - `lib/src/data/` – API clients, models, local cache
  - `lib/src/domain/` – entities, use-cases, repository interfaces
- All network-dependent actions (downloads, approvals, notifications) are currently stubbed via `SnackBar`/bottom sheets and can be wired to REST/Firebase/Spring Boot services.


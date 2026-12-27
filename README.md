# [BRAND NAME] Footwear — outlet app (Flutter)

Flutter app for the footwear outlets: Sales (POS), Stock, Purchase, Reports, Attendance, Employees and Users & access, on Odoo 13 Enterprise. Runs on sample data until the Odoo API is connected.
The design docs (PRD, AppFlow, UISpec, TRD, Schema, Plan) are the source of truth for this app.

## Run

Flutter **3.50.2** / Dart **3.14.2** (pinned in `.fvmrc`).

```sh
flutter pub get
flutter run                                   # mock data (default)
flutter run --dart-define=DATA_SOURCE=odoo \
  --dart-define=ODOO_URL=https://… --dart-define=ODOO_DB=…   # Phase 3+
flutter build apk --release                   # Android APK
flutter test && flutter analyze
```

Demo users (mock): `cashier`, `manager`, `purchase`, `management`, `admin`, password `1234`; attendance PIN `1234`.
Each role sees the tabs from `Schema.md` §4.

## Layout (TRD.md §3)

```
lib/
  core/        env.dart, theme.dart (UISpec tokens), format.dart (money, VAT), router.dart, l10n/ (en, bn ARB)
  models/      catalog, stock, pos, purchase, report, staff, user  (Odoo ids + field names from Schema.md)
  data/
    repositories/   abstract Auth, Catalog, Stock, Pos, Purchase, Report, Staff, Access
    mock/           MockDb (seeded, deterministic) + Mock*Repository
    odoo/           OdooClient (JSON-RPC) + Odoo*Repository
    local/          drift cache + offline queue (Phase 2)
    repositories.dart   the DATA_SOURCE switch
  state/       ChangeNotifier view-models
  features/    auth, home, sales, stock, purchase, reports, attendance, staff, users
  widgets/     UISpec §5 components, bottom nav
assets/fonts/  IBM Plex Sans / Mono, Noto Sans Bengali (OFL)
```

Screens only see the repository interfaces, so swapping mock → Odoo changes no screen.

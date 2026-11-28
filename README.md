# Business Desk – Flutter Windows desktop template

Offline desktop starter: Flutter + SQLite (`sqflite_common_ffi`).

- Sidebar layout: Dashboard (stat cards + bar chart), Customers, Settings
- Customers CRUD on local SQLite with versioned migrations (`lib/db.dart`), search / sort / pagination (done in SQL)
- Light / dark / system theme, English + Arabic (RTL switches automatically)
- Backup / restore of the DB file (validates SQLite header, keeps a `.before-restore` safety copy)
- Export to PDF (Arabic-capable font bundled), JSON, CSV (UTF-8 BOM for Excel)
- CI: `.github/workflows/build-windows.yml` builds, tests, makes a zip + Inno Setup installer and publishes a GitHub Release

Run locally on Windows: `flutter create --platforms=windows --project-name desktop_template .` once, then `flutter run -d windows`.

Add a migration: append a function to `migrations` in `lib/db.dart`.

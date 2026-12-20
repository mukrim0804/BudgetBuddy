<div align="center">

# BudgetBuddy v2

**Offline-First Personal Finance & Monthly Budget Tracker — Built with Flutter & SQLite**

[![CI](https://github.com/mukrim0804/BudgetBuddy/actions/workflows/ci.yml/badge.svg)](https://github.com/mukrim0804/BudgetBuddy/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/Storage-SQLite%20Offline--First-003B57?logo=sqlite&logoColor=white)
![Material 3](https://img.shields.io/badge/UI-Material%203%20(Light%2FDark)-4F46E5)
![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web-10B981)

*A complete production-grade rebuild of my original hand-coded Android Java university app (preserved intact on branch [`legacy/v1-java`](https://github.com/mukrim0804/BudgetBuddy/tree/legacy/v1-java) and tag [`v1-legacy-java`](https://github.com/mukrim0804/BudgetBuddy/releases/tag/v1-legacy-java)).*

</div>

---

## App Preview (Real Android 14 Emulator Captures)

| Dashboard & Net Balance | Financial Analytics | Monthly Category Budgets | Settings & Data Portability |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_dashboard.png" alt="Dashboard" width="210"/> | <img src="docs/screenshots/02_analytics.png" alt="Analytics" width="210"/> | <img src="docs/screenshots/03_budgets.png" alt="Budgets" width="210"/> | <img src="docs/screenshots/04_settings.png" alt="Settings" width="210"/> |

---

## Engineering Evolution: v1 Legacy vs. v2 Rebuild

Preserving [`legacy/v1-java`](https://github.com/mukrim0804/BudgetBuddy/tree/legacy/v1-java) alongside `main` provides a transparent before-and-after benchmark of architecture, security, performance, and testability:

| Engineering Area | v1 Legacy ([`legacy/v1-java`](https://github.com/mukrim0804/BudgetBuddy/tree/legacy/v1-java)) | v2 Production Rebuild (`main`) |
|---|---|---|
| **Platform & UI** | Android-only Java + XML layouts | Cross-platform **Android, iOS, & Web** with **Material 3** (System / Light / Dark) & **Bilingual ID / EN** |
| **Data Storage** | Cloud Firestore only (`O(N)` full-collection scans on save & tab switches) | **100% Offline-First SQLite** (`sqflite`) with indexed `date` & `category` columns + atomic transactions; automatic `WebFinanceRepository` fallback on Web |
| **Security & Privacy** | Plaintext password cached in `SharedPreferences` for auto-login | **Zero-account, zero-cloud-tracking** local vault with schema-validated JSON backup & restore |
| **Financial Precision** | `double` + `Integer.parseInt` (float artifacts like `Rp 50000.0`) | Strict **64-bit `int` IDR** + SQLite `CHECK(amount > 0)` constraint + tabular-figure `Rp 1.250.000` formatting |
| **Core Capabilities** | Add & delete transactions, basic period adapters | **Edit + Swipe-to-Delete w/ Undo**, Net Balance, Daily/Weekly/Monthly/Yearly views, Live Search, Filter/Sort BottomSheet, **Pie & 6-Month Bar Charts**, **Monthly Budgets** (safe / warning / over-budget), **CSV (RFC 4180) + A4 PDF + JSON Export/Restore**, **1-Tap Demo Dataset** |
| **Verification & CI** | Default `ExampleUnitTest` stub | **0-issue `flutter analyze`**, **9/9 unit & widget tests** (real SQLite FFI + dialog lifecycle regression), & **GitHub Actions CI** (Analyze, Test, Web Release, Android APK) |

---

## Architecture & Trade-offs

```mermaid
flowchart TD
    UI["Material 3 Screens\n(Dashboard · Analytics · Budgets · Settings)"]
    CTRL["BudgetController (ChangeNotifier)\nPeriod Ranges · Search/Filter/Sort · Aggregations · Undo"]
    REPO["FinanceRepository (Contract)"]
    SQL["SqliteFinanceRepository\n(sqflite / sqflite_common_ffi)\nIndexed Schema · CHECK(amount > 0) · Atomic replaceAll"]
    WEB["WebFinanceRepository\n(SharedPreferences JSON Store)"]
    SVC["ExportImportService\nRFC 4180 CSV · A4 PDF · Schema-Validated JSON"]

    UI --> CTRL
    CTRL --> REPO
    CTRL --> SVC
    REPO --> SQL
    REPO --> WEB
```

### Key Technical Decisions
- **Exact Integer Currency (`INTEGER` in SQLite, `int` in Dart):** Eliminates floating-point drift (`50000.0`) and enforces `CHECK(amount > 0)` at the database layer as well as form validation.
- **Cross-Platform Repository Abstraction:** Mobile and automated tests run directly against real SQLite (`sqflite` / `sqflite_common_ffi`), while Flutter Web swaps in `WebFinanceRepository` without changing a single UI widget or business rule.
- **Atomic Restore & Seeding:** `replaceAll()` wraps table wipes and batch inserts inside a single SQLite `db.transaction(...)` so malformed or interrupted imports never corrupt local data.
- **Stateful Dialog Controller Ownership:** Dialogs containing `TextField` (`_BudgetLimitDialog`, `_EditNameDialog`) own and dispose their `TextEditingController` inside `State.dispose()` rather than after `await showDialog(...)`, preventing use-after-dispose crashes during exit animations (covered by automated widget regression tests).
- **True Offline Typography:** Uses native Material 3 system typography with `FontFeature.tabularFigures()` instead of runtime remote font fetching—zero network permission overhead and zero offline flicker.

---

## Automated Verification

| Check | Scope | Command |
|---|---|---|
| **Static Analysis** | Strict `flutter_lints` + Flutter 3.50 `material_ui` | `flutter analyze` |
| **Real SQLite Unit Tests** | CRUD, date sorting, `CHECK(amount > 0)`, budgets, atomic `replaceAll`, `clearAll` | `flutter test test/sqlite_repository_test.dart` |
| **Domain & Export Tests** | IDR formatter, ISO week/leap-month/year ranges, RFC 4180 CSV BOM, JSON schema validation, `%PDF-` report bytes | `flutter test test/export_import_and_formatters_test.dart` |
| **End-to-End Widget Flow** | Empty state → Demo seed → Add transaction → Analytics → Budget dialog → Settings dialog → Live ID/EN switch | `flutter test test/widget_test.dart` |
| **Production Builds** | Web release bundle & Android release APK | `flutter build web --release` & `flutter build apk --release` |

---

## Quick Start (Local Development)

### Prerequisites
- Flutter SDK (`stable`, Dart 3.14+)
- Chrome (for Web preview) or Android SDK / physical device (for Android)

### Run Locally

```bash
# 1. Clone & install dependencies
git clone https://github.com/mukrim0804/BudgetBuddy.git
cd BudgetBuddy
flutter pub get

# 2. Verify static analysis & all tests
flutter analyze
flutter test

# 3. Launch live app (Android emulator/device or Chrome)
flutter run
# or web preview:
flutter run -d chrome

# 4. Build release artifacts
flutter build apk --release
flutter build web --release
```

---

## Legacy v1 Archive
Looking for the original university Java/XML Android version built without AI? Switch directly to:
- **Branch:** [`legacy/v1-java`](https://github.com/mukrim0804/BudgetBuddy/tree/legacy/v1-java)
- **Tag:** [`v1-legacy-java`](https://github.com/mukrim0804/BudgetBuddy/releases/tag/v1-legacy-java)

---

<div align="center">
Built by <a href="https://mukrim.my.id/?lang=en">Mukrim</a> · <a href="https://github.com/mukrim0804">GitHub</a>
</div>

# Masroofy — Current Session State

## Where I Am

- Phase: 2 — State management (Bloc/Cubit) complete; review fixes and docs finished
- Current topic: Review fixes — strict amount parsing, delete failure from filtered-empty, Android backup disabled, unused dependency removed, screen refactor, and docs
- Last thing I did: committed the dependency cleanup, two-screen refactor, and docs; 164 tests green and `flutter analyze` clean. Release-signing work remains uncommitted in the working tree, intentionally deferred by the owner and untouched.

## What I Built So Far

- [x] Phase 0 — Project Setup complete (feature-first structure, pubspec packages, DI engine, professional README, MIT LICENSE)
- [x] Localization infrastructure — app_en.arb + app_ar.arb with generated AppLocalizations classes
- [x] Core scaffolding — sealed Failure hierarchy, Result<T> type, light/dark theme matching DESIGN-apple.md, app constants, TransactionType enum
- [x] Configured core type-safe relational Drift schema (Transactions table) with `int amountMinor` + `String currencyCode`
- [x] Built pure TransactionEntity domain class (Equatable, TransactionType enum)
- [x] TransactionRepository contract + Drift implementation with error mapping, failure causes, corrupt-row skipping, newest-first ordering (date desc, id desc), in-memory `AppDatabase.forTesting`
- [x] Use cases — AddTransaction, DeleteTransaction, WatchTransactions, FilterTransactions, GetDashboardSummary
- [x] Money utilities — CurrencyInfo, MoneyFormatter, MoneyParser with Arabic-Indic/Eastern Arabic digit and separator normalization; MoneyText forces LTR
- [x] Strict amount parsing — rejects thousands separators, extra fraction digits, multiple separators, non-digits, empty input, and overflow (`ValidationCode.amountInvalid`, localized en/ar, inline error with glyph, amount input formatter filtering digits + `. , ٫`, cubit rejects null without calling the use case)
- [x] Bloc/Cubit state management — sealed Equatable states, Failure objects in error states, zero business logic in cubits
- [x] TransactionsCubit — watches the stream, search/type filters, delete with confirmation, silent reload, delete failure keeps list visible including `TransactionsFilteredEmpty` via `TransactionsFilteredActionFailed`
- [x] Transactions screen — loading/empty/loaded/filtered-empty/error states, reusable overflow-safe TransactionRow, AppChoiceChip, localized categories
- [x] AddTransactionCubit + manual entry screen — amount parsing, active settings currency, type/category chips, date picker, description, inline errors, success snackbar
- [x] DashboardCubit + Dashboard screen — active-currency totals only, recent 5 across all currencies with each row's own currency code, error retry
- [x] SettingsCubit (Hydrated) + Settings screen — theme mode, language (follow device/en/ar), currency with helper text; defaults system/null/EGP, fallback locale Arabic
- [x] App shell with five bottom tabs and Quick Add route; root `MasroofyApp` bound to settings theme/locale and bloc observer
- [x] Design tokens aligned with DESIGN-apple.md (single accent, no red/green income vs expense, 44px+ targets, directional layouts)
- [x] Android backup disabled for privacy — `allowBackup="false"`, `fullBackupContent` and `dataExtractionRules` XML exclude all backup and device transfer
- [x] Unused `google_generative_ai` dependency removed; `pubspec.lock` refreshed
- [x] Structural refactor — every custom widget in its own file under `presentation/widgets/` (shared ones in `core/widgets/`), `AppTheme` split under `core/theme/`, oversized tests split with helpers; both transactions screens under 150 lines (142 and 129)
- [x] Test suite — 164 tests: unit, use-case, bloc_test, widget en/ar RTL, in-memory repository, DI-backed app flow
- [x] GitHub Actions CI workflow (analyze + test)
- [ ] Release signing + applicationId finalized — intentionally deferred by the owner; unfinished uncommitted signing work (`.gitignore`, `android/.gitignore`, `android/app/build.gradle.kts`, `docs/RELEASE.md`, untracked `android/build/reports/`) exists in the working tree and must be finished, reviewed, and committed before any build is distributed or uploaded

## Current File I'm Working On

None — review fixes and docs are committed. The release-signing changes in the working tree are owner-deferred and intentionally left uncommitted and untouched.

## My Last Question

None — all Phase 2 and review decisions were answered by the owner.

## What I Was Told

Backup policy: privacy over recovery — no cloud backup and no device-to-device transfer. Amount input allows no thousands separators and exactly one decimal separator. Release signing and applicationId are deliberately out of scope; committed HEAD still uses the DEBUG key and `com.masroofy.masroofy`, and the uncommitted signing work must be finished, reviewed, and committed before any build is distributed or uploaded. The Phase 4 constraints (no shipped API key; explicit consent before money data reaches the free Gemini tier; update README privacy wording; check age policy) must be respected. Currency changes only affect new transactions and dashboard totals, never converting or relabeling existing amounts; dashboard totals include only the active currency while recent rows keep their own currency codes.

Standing instruction: never push to git — commit locally only; the owner pushes when ready. Never create, generate, or commit a keystore, password, or any secret.

## What I'm Trying to Do Right Now

Review fixes and docs are complete: 164/164 tests green, `flutter analyze` clean. Next is Phase 3 (categories table, budgets, migrations) or the Analytics screen when the owner decides; receipt scan remains postponed and voice input is post-V1. Release signing remains intentionally deferred and uncommitted.

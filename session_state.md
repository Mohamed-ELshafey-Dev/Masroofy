# Masroofy — Current Session State

## Where I Am

- Phase: 2 — State management (Bloc/Cubit) complete
- Current topic: Structural refactor — widget extraction, file-size splits, and docs
- Last thing I did: extracted screen widgets into `presentation/widgets/`, split `app_theme.dart` under `core/theme/`, split oversized test files with shared helpers, and added file-size/widget rules; 157 tests green and `flutter analyze` clean

## What I Built So Far

- [x] Phase 0 — Project Setup complete (feature-first structure, pubspec packages, DI engine, professional README, MIT LICENSE)
- [x] Localization infrastructure — app_en.arb + app_ar.arb with generated AppLocalizations classes
- [x] Core scaffolding — sealed Failure hierarchy, Result<T> type, light/dark theme matching DESIGN-apple.md, app constants, TransactionType enum
- [x] Configured core type-safe relational Drift schema (Transactions table) with `int amountMinor` + `String currencyCode`
- [x] Built pure TransactionEntity domain class (Equatable, TransactionType enum)
- [x] TransactionRepository contract + Drift implementation with error mapping, failure causes, corrupt-row skipping, newest-first ordering (date desc, id desc), in-memory `AppDatabase.forTesting`
- [x] Use cases — AddTransaction, DeleteTransaction, WatchTransactions, FilterTransactions, GetDashboardSummary
- [x] Money utilities — CurrencyInfo, MoneyFormatter, MoneyParser with Arabic-Indic/Eastern Arabic digit and separator normalization; MoneyText forces LTR
- [x] Bloc/Cubit state management — sealed Equatable states, Failure objects in error states, zero business logic in cubits
- [x] TransactionsCubit — watches the stream, search/type filters, delete with confirmation, silent reload, delete failure keeps list visible
- [x] Transactions screen — loading/empty/loaded/filtered-empty/error states, reusable overflow-safe TransactionRow, AppChoiceChip, localized categories
- [x] AddTransactionCubit + manual entry screen — amount parsing, active settings currency, type/category chips, date picker, description, inline errors, success snackbar
- [x] DashboardCubit + Dashboard screen — active-currency totals only, recent 5 across all currencies with each row's own currency code, error retry
- [x] SettingsCubit (Hydrated) + Settings screen — theme mode, language (follow device/en/ar), currency with helper text; defaults system/null/EGP, fallback locale Arabic
- [x] App shell with five bottom tabs and Quick Add route; root `MasroofyApp` bound to settings theme/locale and bloc observer
- [x] Design tokens aligned with DESIGN-apple.md (single accent, no red/green income vs expense, 44px+ targets, directional layouts)
- [x] Test suite — 157 tests: unit, use-case, bloc_test, widget en/ar RTL, in-memory repository, DI-backed app flow
- [x] GitHub Actions CI workflow (analyze + test)
- [x] Structural refactor — every custom widget in its own file under `presentation/widgets/` (shared ones in `core/widgets/`), `AppTheme` split into token/light/dark/builder/text-theme files under `core/theme/`, oversized test files split with helpers in `test/helpers/`; all hand-written `lib/` files ≤162 lines and all test files ≤236 lines; 157 tests unchanged

## Current File I'm Working On

None — refactor is committed and the tree is green.

## My Last Question

None — all Phase 2 decisions were answered by the owner (ordering, cross-screen watch refresh, currency semantics, locale fallback, exact session_state template).

## What I Was Told

Changing currency only affects new transactions and dashboard totals; existing amounts are never converted or relabeled (stated in the currency row helper text en + ar). Dashboard totals include only the active currency while recent transactions span all currencies using each row's own `currencyCode`. Never sum raw minor units across currencies. Keep `ValidationCode.amountNotPositive`, normalize Arabic digits/separators in MoneyParser, force LTR for money text in Arabic, and keep the exact session_state.md template.

Standing instruction: never push to git — commit locally only; the owner pushes when ready.

## What I'm Trying to Do Right Now

Refactor is complete: 157/157 tests green, `flutter analyze` clean, docs updated. Next is Phase 3 (categories table, budgets, migrations) or the Analytics screen when the owner decides; receipt scan remains postponed and voice input is post-V1.

# Masroofy — Current Session State

## Where I Am

- Phase: 2 — State management (Bloc/Cubit) complete; validation fixes and docs finished
- Current topic: Platform-native scroll physics wired app-wide with `AppScrollBehavior`
- Last thing I did: added `AppScrollBehavior` (bouncing on iOS, clamping on Android, Material defaults elsewhere), set it as `MaterialApp.scrollBehavior`, and added platform/root wiring tests; 233 tests green and `flutter analyze` clean.

## What I Built So Far

- [x] Phase 0 — Project Setup complete (feature-first structure, pubspec packages, DI engine, professional README, MIT LICENSE)
- [x] Localization infrastructure — app_en.arb + app_ar.arb with generated AppLocalizations classes
- [x] Core scaffolding — sealed Failure hierarchy, Result<T> type, light/dark theme matching DESIGN-apple.md, app constants, TransactionType enum
- [x] Configured core type-safe relational Drift schema (Transactions table) with `int amountMinor` + `String currencyCode`
- [x] Built pure TransactionEntity domain class (Equatable, TransactionType enum)
- [x] TransactionRepository contract + Drift implementation with error mapping, failure causes, corrupt-row skipping, newest-first ordering (date desc, id desc), in-memory `AppDatabase.forTesting`
- [x] Use cases — AddTransaction, DeleteTransaction, WatchTransactions, FilterTransactions, GetDashboardSummary
- [x] Money utilities — CurrencyInfo, MoneyFormatter, MoneyParser with Arabic-Indic/Eastern Arabic digit and separator normalization; MoneyText forces LTR
- [x] Strict amount parsing — rejects thousands separators, a comma followed by exactly 3 trailing digits (ambiguous on 3-decimal currencies, including Arabic-Indic digits), extra fraction digits, multiple separators, non-digits, empty input, and overflow (`ValidationCode.amountInvalid`, localized en/ar, inline error with glyph, amount input formatter filtering digits + `. , ٫`)
- [x] Amount paste feedback — invisible/whitespace characters are stripped silently; other disallowed characters keep the previous value and show the inline amount error with its glyph, clearing on valid input; en/ar widget and formatter tests
- [x] Note length validation — `AppConstants.maxDescriptionLength = 500`, checked in `AddTransactionUseCase` by Unicode code points after amount and category validation; Drift `description` column allows 1000 UTF-16 units (deliberately 2x) with a guard linking it to the constant; localized en/ar message with the 500 limit; user text is never truncated; tests cover 500/501, emoji boundaries, end-to-end use-case + repository with in-memory DB, localizer, and en/ar inline error with glyph
- [x] Analytics domain — `AnalyticsSummary`, `MonthlyTotal`, `CategoryTotal`, and `GetAnalyticsSummaryUseCase`; active currency only, 4-month window ending at selected month oldest first with zero-filled months, selected-month expenses by category largest first and ties by name; tests cover empty, mixed currencies, month boundaries, year boundary, 5-months-back exclusion, zero-fill, and ordering
- [x] Analytics presentation (cubit/states only) — sealed Equatable `AnalyticsState` variants and `@injectable AnalyticsCubit`; load cancels any previous subscription, selectMonth and setCurrency recompute from last data without re-subscribing, `selectedMonth` exposes the active month, `retry()` reloads with the current currency/month and is a no-op before load, Empty only for an empty transaction list, close cancels the subscription; fake-based bloc tests cover success, empty, error, retry after failure preserving the selected month, month/currency selection, selected month retention, and close
- [x] Analytics screen — shared dark `AppBar` with `AnalyticsTitle`, dark header tile with inset month selector (next disabled at current month, RTL-aware chevrons, 44px targets, period caption), and selected-month totals; four-month grouped bar comparison with subtitle, legend, left-to-right time axis, and baseline; category donut with track, total in center, and outlined rows per category (tint dot, localized name, amount, percentage); loading/empty/error+retry states, empty month stays loaded with section messages; Western digits in en/ar/ar_EG, localized en/ar strings, dark-tile theme tokens, screen-reader labels for bars, donut, and rows; en/ar RTL widget tests including 360px dark theme, replaced shell placeholder; refined against saved Stitch reference `docs/design/analytics_stitch.html` without nonfunctional Stitch controls
- [x] Bloc/Cubit state management — sealed Equatable states, Failure objects in error states, cubits map use case results to states; input parsing boundary documented in AGENT_INSTRUCTIONS
- [x] TransactionsCubit — watches the stream, search/type filters, delete with confirmation, silent reload, delete failure keeps list visible including `TransactionsFilteredEmpty` via `TransactionsFilteredActionFailed`
- [x] Transactions screen — loading/empty/loaded/filtered-empty/error states, reusable overflow-safe TransactionRow, AppChoiceChip, localized categories
- [x] AddTransactionCubit + manual entry screen — single immutable `AddTransactionInput` carries raw form values; cubit parses amount, emits fresh `amountInvalid` directly without `Submitting` or calling the use case, trims description, builds entity, assigns active settings currency, shows inline errors and success snackbar; double invalid taps keep the error visible with no spinner flash
- [x] DashboardCubit + Dashboard screen — active-currency totals only, recent 5 across all currencies with each row's own currency code, error retry
- [x] SettingsCubit (Hydrated) + Settings screen — theme mode, language (follow device/en/ar), currency with helper text; defaults system/null/EGP, fallback locale Arabic
- [x] App shell with five bottom tabs and Quick Add route; root `MasroofyApp` bound to settings theme/locale and bloc observer
- [x] Design tokens aligned with DESIGN-apple.md (single accent, no red/green income vs expense, 44px+ targets, directional layouts)
- [x] Platform-native scroll physics — `AppScrollBehavior` (bouncing + range-maintaining on iOS, clamping + range-maintaining on Android, Material defaults on other platforms) set via root `MaterialApp.scrollBehavior`; tests cover both targets, fallback, and root wiring (233 total)
- [x] Android backup disabled for privacy — `allowBackup="false"`, `fullBackupContent` and `dataExtractionRules` XML exclude all backup and device transfer
- [x] Unused `google_generative_ai` dependency removed; `pubspec.lock` refreshed
- [x] Structural refactor — every custom widget in its own file under `presentation/widgets/` (shared ones in `core/widgets/`), `AppTheme` split under `core/theme/`, oversized tests split with helpers; both transactions screens under 150 lines (142 and 120)
- [x] Test suite — 233 tests: unit, use-case, bloc_test, widget en/ar RTL, in-memory repository, DI-backed app flow
- [x] GitHub Actions CI workflow (analyze + test)
- [ ] Release signing + applicationId finalized — deliberately deferred by the owner; committed HEAD signs release builds with the DEBUG key and uses applicationId com.masroofy.masroofy; both must be finished before any build is distributed or uploaded

## Current File I'm Working On

None — analytics domain, cubit/states, and screen are committed.

## My Last Question

None — all Phase 2 and review decisions were answered by the owner.

## What I Was Told

Backup policy: privacy over recovery — no cloud backup and no device-to-device transfer. Amount input allows no thousands separators and exactly one decimal separator. A comma followed by exactly 3 digits is always rejected as an ambiguous thousands separator. Notes are never truncated on input; length is validated in Unicode code points against 500. The Phase 4 constraints (no shipped API key; explicit consent before money data reaches the free Gemini tier; update README privacy wording; check age policy) must be respected. Currency changes only affect new transactions and dashboard totals, never converting or relabeling existing amounts; dashboard totals include only the active currency while recent rows keep their own currency codes.

Standing instruction: never push to git — commit locally only; the owner pushes when ready. Never create, generate, or commit a keystore, password, or any secret.

## What I'm Trying to Do Right Now

Analytics screen is complete and refined against the Stitch reference; platform-native scroll physics are wired through `AppScrollBehavior`. 233/233 tests green, `flutter analyze` clean. Next is Phase 3 (categories table, budgets, migrations) when the owner decides; receipt scan remains postponed and voice input is post-V1.

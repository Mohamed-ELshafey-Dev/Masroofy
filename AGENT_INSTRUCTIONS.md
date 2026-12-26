# AGENT_INSTRUCTIONS.md

Working agreements for AI agents (and humans) touching this repository.
Read this before editing anything.

> Last verified against the repo at commit `f342c64`. If the code and this file
> disagree, the code wins — then fix this file in the same PR.

---

## Project

**Masroofy (مصروفي)** — bilingual (Arabic RTL / English LTR) personal finance
tracker. 100% offline, AI-assisted transaction entry. Flutter + Bloc + Drift.

Current phase: **Phase 2 — State management (Bloc/Cubit) — complete.** Next is
Phase 3 (categories/budgets and migrations) per the career roadmap.

- Done: `transactions` domain + data layers, use cases (add/delete/watch/filter),
  `TransactionsCubit` + Transactions screen, `AddTransactionCubit` + manual entry
  form, `GetDashboardSummaryUseCase` + `DashboardCubit` + Dashboard screen,
  Analytics domain + `AnalyticsCubit`/states + Analytics screen, hydrated
  `SettingsCubit` + Settings screen, bottom-tab shell, money parser/formatter
  with minor units + currency codes, en/ar localization.
- Not started: categories feature, chat-style Quick Add, AI (Gemini / ML Kit).
- The receipt-scan feature is postponed; voice input is post-V1. Do not start them.

---

## Commands

```bash
flutter pub get                                          # also runs gen-l10n
dart run build_runner build --delete-conflicting-outputs # AFTER any @injectable/@DriftDatabase change
flutter analyze                                          # must be clean before commit
flutter test                                             # must pass before commit
flutter run
```

---

## Hard rules

1. **Never hand-edit generated files.** They are overwritten by codegen:
   - `lib/injection.config.dart`
   - `lib/core/database/app_database.g.dart`
   - `lib/l10n/app_localizations*.dart`
2. **Run `build_runner` after adding or changing any annotation**
   (`@injectable`, `@LazySingleton`, `@DriftDatabase`, `@freezed`).
3. **Verify before committing**: `flutter analyze` + `flutter test`.
4. **Atomic commits** — one logical change per commit. If a diff does not match
   its message, split it. Conventional Commit prefixes: `feat:`, `fix:`,
   `refactor:`, `chore:`, `docs:`, `test:`.
5. **Never push.** Do not run `git push` or anything else that publishes to a
   remote. Verify, commit locally, then stop — the owner pushes when ready.
6. **Uncommitted code does not exist.** Progress claims are verified against the
   committed repo, not against `session_state.md` or local-only folders.
7. **Don't make product/architecture decisions silently.** Items under
   "Open decisions" below belong to the owner — propose options, don't pick.
8. session_state.md describes the project, never the state of a particular machine or clone.

---

## Architecture

```
presentation (cubit/bloc, screens, widgets)
        ↓ depends on
domain       (entities, repository contracts, use cases)   ← knows nothing about data
        ↑ depends on
data         (repository impls, drift tables, models)
```

- **Dependency rule**: `domain` must never import `data` or `presentation`.
  `data` implements the contracts `domain` declares.
- Entities are pure Dart (`Equatable`), no Drift types, no JSON.
- Feature-first layout: `lib/features/<feature>/{data,domain,presentation}`.
- Presentation talks to **use cases only**, never to a repository directly.

---

## Conventions

### Error handling — never throw across a layer boundary

```dart
sealed class Result<T> {}          // Success<T> | Failed<T>
sealed class Failure {}            // DatabaseFailure | ValidationFailure | UnexpectedFailure
```

- Repository methods return `Future<Result<T>>` and wrap DB work in
  `try/catch` → `Failed(DatabaseFailure(..., stackTrace: s))`.
- Use cases validate input first → `Failed(ValidationFailure(...))`, then delegate.
- Consumers `switch` on the result — the compiler enforces exhaustiveness.
- Corrupt/unknown DB values → `UnexpectedFailure`, not `DatabaseFailure`.

### Enums over strings

`TransactionType { income, expense }` lives in `lib/core/utils/transaction_type.dart`.
The Drift column stays `text()`: write `type.label`, read with
`TransactionType.tryFromString(...)` (returns `null` instead of throwing).

### Input validation

- Note limit is enforced by AddTransactionUseCase in Unicode code points. The Drift column limit is deliberately 2x because Drift validates UTF-16 units. Any new text column with a user-facing limit needs the same treatment (see category, max 100, in Phase 3).
- Amount paste: invisible/format characters are stripped, any other disallowed character is rejected with an inline error.

### State management (Bloc/Cubit)

- States are **sealed** classes extending `Equatable`. Every `switch` over a
  state must be exhaustive — no `default:`.
- Explicit variants over flags: `Initial`, `Loading`, `Empty`, `Loaded`, `Error`.
  "No data" is decided once, in the Cubit (`Empty`), not re-checked in widgets.
- **Error states hold the `Failure` object, not a formatted string**, so the UI
  can pick localized text (Phase 5).
- Action failures that must keep the screen populated subclass the loaded state
  (e.g. `TransactionsActionFailed extends TransactionsLoaded`) so the list
  survives; consumers match the subclass **before** the base class.
- Cubits contain **zero business logic**: call a use case, map `Result` → state.
  Validation and rules belong in use cases.
- Cubits are `@injectable` (factory), never singletons — they are tied to a
  widget's lifecycle.
- Amount text parsing happens in AddTransactionCubit via AddTransactionInput; a comma followed by exactly 3 digits is always rejected as an ambiguous thousands separator.

### Dependency injection

- Annotate the concrete class: `@LazySingleton(as: TransactionRepository)` for
  repositories/singletons, `@injectable` for use cases and cubits.
- Register the root via `configureDependencies()` in `lib/injection.dart`.

### Localization

- Every user-facing string lives in `lib/l10n/app_en.arb` + `app_ar.arb`.
- Read with `AppLocalizations.of(context)!`. Never hardcode strings in widgets.
- `l10n.yaml` points at `lib/l10n`; regenerate via `flutter pub get`.
- Layout must be RTL-safe from day one: prefer directional primitives
  (`EdgeInsetsDirectional`, `AlignmentDirectional`, `Directionality`) over
  hardcoded left/right. Arabic text runs 20–30% longer than English — test fixed-width
  widgets with the Arabic string.

### Design system

`DESIGN-apple.md` is the **single source of truth** for UI. Read it before
building any screen or widget.

- Use `Theme.of(context)` and `AppTheme.light` / `AppTheme.dark`. No inline
  `Color(0x...)` in widgets.
- **One accent color only**: Action Blue `#0066CC` (dark mode `#2997FF`).
- **No red/green income-vs-expense coding.** There is no `incomeColor` /
  `expenseColor` in this project — do not invent them. Distinguish transaction
  types with sign, label, and icon, not hue.
- The error color is reserved for validation and destructive actions only.
- Secondary text uses `ink-secondary` (`#6E6E73` light / `#98989D` dark), never
  `ink-muted-48`.
- Touch targets are at least 44×44 on every tappable element.
- Typography: SF Pro + Cairo for Arabic. Numerals stay Western digits (`123`).
- Scroll physics are app-wide via `AppScrollBehavior`: bouncing on iOS, clamping on Android; don't set per-list `physics`.
- Charts: category charts carry visible text labels; time-axis charts do **not**
  mirror in RTL.

### UI reference workflow

Visual references are generated with **Google Stitch** before Flutter
implementation. Always include the `DESIGN-apple.md` constraints in the prompt
(single accent, no shadows/gradients, RTL-first, Arabic copy) and request both
light and dark variants. A reference is for layout and hierarchy only — never
copy generated code; implement in Flutter on top of the layers above. Saved
references live under `docs/design/` (for example
`docs/design/analytics_stitch.html`).

### Testing

- Use hand-written fakes (see `test/helpers/fake_transaction_repository.dart`),
  not generated Mockito mocks — the project has no mock codegen step. Fakes also
  record call arguments so tests can assert delegation.
- Use cases: test validation failures *and* delegation.
- Cubits: `bloc_test` for every state transition, success and failure paths.
- Tests mirror the `lib/` structure under `test/`.

### File size & widgets

File size: keep hand-written Dart files under ~150 lines (hard cap 200 in lib/). Every custom
widget goes in its own file: feature widgets in presentation/widgets/, shared ones in core/widgets/.

---

## Open decisions (owner: Mohamed — do not resolve unilaterally)

None currently. Phase 2 decisions resolved by the owner: transactions are ordered
newest first (date desc, id desc) in the repository; cross-screen refresh uses the
`watchTransactions()` stream; changing currency only affects new transactions and
dashboard totals and never converts/relabels existing amounts; unsupported device
locales fall back to Arabic (RTL-first).

---

## Known debt (each has an owning phase)

| Debt | Phase |
|---|---|
| `category` is free text; roadmap wants `CategoriesTable` + FK + `BudgetsTable` | 3 |
| No `MigrationStrategy`; `schemaVersion` is 1 and nothing has shipped yet | 3 |
| No Android permissions yet (`INTERNET`, `CAMERA`, `RECORD_AUDIO`); iOS usage descriptions missing | 4 |
| iOS backup exclusion (`NSURLIsExcludedFromBackupKey` on the database file) before any iOS release | iOS release |
| Committed HEAD still signs release builds with the DEBUG key and still uses applicationId com.masroofy.masroofy (TODO). Both must be finished, reviewed and committed before any build is distributed or uploaded. Owner deferred this deliberately. | Release |
| `pubspec.yaml` description is still the Flutter placeholder | 8 |

---

## Phase 4 constraints

- (a) No API key shipped inside the app — use Firebase AI Logic with App Check.
- (b) The free Gemini tier may use submitted content to improve Google products, so
  money data needs an explicit consent screen first.
- (c) Update the README privacy wording ("no cloud") before any AI feature ships.
- (d) Check the age policy for a youth-oriented app.

---

## Layout

```
lib/
├── core/
│   ├── ai/            → Gemini client, ML Kit wrapper      (empty — Phase 4)
│   ├── database/      → Drift schema + generated code
│   ├── error/         → Failure hierarchy, Result<T>
│   ├── localization/  → failure/category localizers, locale resolver
│   ├── observers/     → AppBlocObserver
│   ├── scroll/        → AppScrollBehavior (platform-specific scroll physics)
│   ├── theme/         → AppTheme light/dark
│   ├── utils/         → constants, TransactionType, money parser/formatter
│   └── widgets/       → MoneyText, AppChoiceChip
├── features/
│   ├── transactions/
│   │   ├── data/repositories/      → TransactionRepositoryImpl
│   │   ├── domain/{entities,repositories,usecases,value_objects}/
│   │   └── presentation/{cubit,pages,widgets}/
│   ├── dashboard/{domain,presentation}/
│   ├── settings/presentation/      → SettingsCubit + SettingsScreen
│   ├── shell/presentation/         → AppShell bottom tabs
│   ├── analytics/                  → domain + cubit/states/screen/widgets
│   └── quick_add/                  → scaffolded (not started)
├── l10n/              → ARB sources + generated localizations
├── injection.dart     → configureDependencies()
└── main.dart          → MasroofyApp
test/
├── helpers/           → shared fakes and DI test setup
└── features/…         → mirrors lib/features/
```

`session_state.md` (repo root) tracks where the work currently stands — update it
last, after the code is committed. It is a secondary signal; the committed code
is the ground truth.

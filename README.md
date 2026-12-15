# PocketFlow

[![CI](https://github.com/Liyu-Desta/PocketFlow-mobile-app/actions/workflows/ci.yml/badge.svg)](https://github.com/Liyu-Desta/PocketFlow-mobile-app/actions/workflows/ci.yml)

A simple, private money tracker built with Flutter. Record income and expenses, set monthly budgets per category,
track saving goals and see where your money goes. Everything is stored on the device: there is no account, no server
and no tracking.

**[Open the web app](https://liyu-desta.github.io/PocketFlow-mobile-app/)** (starts empty; tap "Load example data" to look around) ·
**[Download the Android APK](https://github.com/Liyu-Desta/PocketFlow-mobile-app/releases/latest)**

| Home | Analytics | Budgets | Add transaction |
| --- | --- | --- | --- |
| ![Home screen](docs/screenshots/home.jpg) | ![Analytics screen](docs/screenshots/analytics.jpg) | ![Budgets screen](docs/screenshots/budgets.jpg) | ![Add transaction screen](docs/screenshots/add-transaction.jpg) |

## Features

- **Transactions:** add, edit and delete income and expenses with a category, date and note. Search and filter the
  full history; swipe to delete, with undo.
- **Home:** total balance (starts at 0; tap the pencil to enter the money you have now, which is not counted as
  income), this month's income and spending, a saving goal and a weekly spending comparison.
- **Budgets:** a monthly limit per category. Each one shows "On track", "Almost there" (from 75%) or "Limit reached",
  plus how much is left for the rest of the month.
- **Saving goals:** a target amount and how much is saved so far.
- **Analytics:** spending by category as a chart, for this month, the last 3 months or this year, compared with the
  period before; and income against expenses over the last 6 months.
- **Settings:** light, dark or system theme; currency (Ethiopian Birr by default, also USD, EUR, GBP and KES);
  export to a CSV file; load example data; clear all data.

## How it is built

| Part | Choice |
| --- | --- |
| UI | Flutter (Material 3), following the design in [`design/`](design) |
| State | Riverpod `Notifier`s in [`lib/state/providers.dart`](lib/state/providers.dart) |
| Storage | Hive CE, on the device; records are stored as JSON |
| Charts | fl_chart |
| Logic | Plain Dart functions in [`lib/logic/`](lib/logic), so they are easy to test |

```
lib/
  models/    Transaction, Budget, SavingsGoal, settings and categories
  data/      the storage layer (Hive on devices, in-memory for tests)
  state/     app state and actions
  logic/     money calculations, CSV export and example data
  screens/   Home, Analytics, Budgets, Settings, Add/Edit, All transactions
  widgets/   shared widgets
test/        unit, state and widget tests
```

The CSV export escapes commas and quotes, and puts an apostrophe before text that starts with `=`, `+`, `-` or `@`,
so that a spreadsheet does not run it as a formula.

## Testing

32 automated tests cover the money calculations (month boundaries, budget thresholds, period comparisons), the CSV
export, saving and reloading data, and full user flows through the screens: adding, editing and deleting a
transaction, rejecting empty or zero amounts, budget warnings, changing the currency, and saving your name. The tests found a text
overflow on narrow phone screens, which was fixed.

GitHub Actions runs formatting checks, `flutter analyze` and the tests on every push and pull request. Pushes to `main`
deploy the web demo to GitHub Pages, and version tags (`v1.0.0`) build an Android APK and attach it to a release.

## Run it yourself

Requires Flutter 3.32 or later.

```bash
flutter pub get
flutter test
flutter run            # on a connected phone or emulator
flutter run -d chrome  # in the browser
```

## Background

The screens were first designed in Google Stitch (the original designs are in [`design/`](design)). The app was then
built in Flutter with help from an AI coding assistant, and reviewed, tested and run by me.

Planned next: recurring transactions, receipts from a photo, and splitting bills with friends.

## Licence

[MIT](LICENSE)

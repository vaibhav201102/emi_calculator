# Loan EMI Calculator (Flutter Web)

A small, reusable Flutter widget that calculates the monthly EMI and the total interest for a loan. It runs as a Flutter Web app.

**Live demo:** `https://<your-github-user>.github.io/emi_calculator/` (GitHub Actions deploys it on every push to `main`)

## Features

- **Inputs:** loan amount (₹), interest rate (% p.a.), and tenure in **years or months**
- **Outputs:** monthly EMI, total interest and total payable, plus a bar showing the principal/interest split
- **Live calculation:** the result updates as you type. It only appears when all three inputs are valid, so a half-typed value never shows a wrong EMI.
- **Validation:**

  | Field  | Rule |
  |--------|------|
  | Amount | ₹1,000 – ₹10,00,00,000. Grouping commas are allowed (`5,00,000`). |
  | Rate   | 0 – 50 % p.a., up to 2 decimals. 0 % is supported (no-cost EMI). |
  | Tenure | Whole numbers, 1 month – 30 years (360 months). |

  - Letters are blocked at the keyboard. Range checks show a clear message under the field.
  - Errors appear only after you touch a field, so the form doesn't open covered in red.
- Amounts are formatted with Indian digit grouping (`₹13,16,051.95`).
- The layout is responsive: full width on phones, capped at 480 px on desktop.

## Formula

```
EMI = P · r · (1 + r)^n / ((1 + r)^n − 1)
r = annual rate / 12 / 100,  n = tenure in months
```

- **0 % interest:** the formula would divide by zero, so EMI = P / n.
- **Rounding:** money values are rounded to paise. Total payable is computed from the *unrounded* EMI × n, so rounding error isn't multiplied over 360 months.

## Project structure

```
lib/
  main.dart                 # demo app shell (MaterialApp + page)
  emi_calculator.dart       # public exports
  src/emi.dart              # pure EMI calculation (no Flutter imports)
  src/validators.dart       # parsing, limits, validators, ₹ formatting
  src/emi_calculator.dart   # EmiCalculator widget (UI only)
test/
  emi_test.dart                     # formula, validators, formatting
  emi_calculator_widget_test.dart   # end-to-end widget behaviour
```

The calculation and validation are plain Dart with no Flutter imports, which keeps them easy to unit-test and reuse (for example on a backend or in a mobile app). `EmiCalculator` is a drop-in widget with an `onResult` callback so a host screen can react to results.

```dart
EmiCalculator(onResult: (r) => debugPrint('EMI: ${r?.monthlyEmi}'))
```

## Run locally

Requires the Flutter stable SDK (built with 3.41).

```bash
flutter pub get
flutter run -d chrome
flutter test
flutter build web --release
```

## Tests

18 tests:

- Formula results checked against known bank-calculator values (₹10 L @ 10 % for 20 yrs → ₹9,650.22)
- Edge cases: 0 % interest, 1-month tenure, maximum limits
- Parser and validator boundaries
- Indian number formatting
- Widget flows: live calculation, years/months toggle, error display, letter blocking, reset

## Trade-offs / what I'd add next

- `double` is accurate to the paisa for these ranges. A production lending app would use integer paise or a decimal type end to end.
- Possible additions: an amortisation schedule (month-by-month table), sliders next to the text fields, prepayment scenarios, and localisation via `intl`.

## Disclosure

I built this with help from an AI coding assistant (Claude Code). I reviewed the design decisions, the validation rules and the tests, and I can walk through any part of the code.

<img src="assets/readme/logo.png" width="96" alt="App icon">

# Loan EMI Calculator: Flutter (Web · Android · iOS)

A responsive, reusable Flutter component, running on the web, Android and iOS from one codebase, that calculates the monthly EMI and the total interest for a loan, with a breakdown of principal versus interest and a year-by-year repayment schedule.

**Live demo:** https://vaibhav201102.github.io/emi_calculator/
(GitHub Actions runs the analyzer and tests on every push to `main`, then deploys.)

## Features

| | |
|---|---|
| **Inputs** | Loan amount (₹), interest rate (% p.a.), and tenure in **years or months**. Each input has a text field and a slider, kept in sync. |
| **Outputs** | Monthly EMI (hero card, count-up animation), total interest, total payable |
| **Visuals** | Animated donut of principal vs interest; yearly amortisation table with a repayment-progress bar |
| **Validation** | Range checks with clear messages, shown only after a field is touched. Letters are blocked at the keyboard. |
| **UX details** | Indian digit grouping while typing (`10,00,000`, caret preserved). Switching years ⇄ months keeps the same loan (20 yrs → 240 mo). Copy-summary button. Reset button. |
| **Theming** | Material 3 in light and dark, toggled from the header. Brand colours come from a `ThemeExtension`, not hard-coded hex values. |
| **Layout** | Two columns at ≥ 900 px; stacked on phones. Uses `LayoutBuilder`, so it adapts to its container rather than the screen. |
| **Mobile** | Native Android and iOS apps from the same code. Numeric keypads; the keyboard closes when you tap outside a field or scroll (iOS number pads have no "Done" key). Safe-area aware. |
| **App icon** | Drawn in code by `AppLogoPainter` (the results donut around a ₹ sign). One source produces every icon, regenerated with `flutter test tool/generate_icons.dart`:<br>• the header logo<br>• web favicon and PWA icons (standard and maskable), Apple touch icon<br>• Android adaptive icon (gradient background, foreground, and a monochrome layer for Android 13 themed icons) plus legacy mipmaps<br>• the full iOS AppIcon set, flattened with no alpha channel so App Store Connect accepts it |
| **Dependencies** | Only `material_ui`, Flutter's Material library, which moved out of the SDK in 3.47. No chart or state packages; the donut chart is a `CustomPainter`. |

### Validation rules

| Field  | Rule |
|--------|------|
| Amount | ₹1,000 – ₹10,00,00,000. The slider covers ₹10K – ₹1Cr; you can type values above that. |
| Rate   | 0 – 50 % p.a., up to 2 decimals. 0 % is supported (no-cost EMI). |
| Tenure | Whole numbers, 1 month – 30 years (360 months). |

## Formula

```
EMI = P · r · (1 + r)^n / ((1 + r)^n − 1)
r = annual rate / 12 / 100,  n = tenure in months
```

- **0 % interest:** the formula would divide by zero, so EMI = P / n.
- **Rounding:** money is rounded to paise. Totals use the unrounded EMI × n, so rounding error isn't multiplied over 360 months. The amortisation schedule uses the same unrounded EMI, so its interest column adds up to the headline "Total interest".
- **Final month:** the last payment absorbs any leftover paise, so the balance closes at exactly ₹0.

## Architecture

```
lib/
  main.dart                      # App shell: header, theme-mode toggle
  emi_calculator.dart            # Public exports (the "package" surface)
  src/
    emi.dart                     # Pure Dart: EMI + amortisation schedule
    validators.dart              # Limits, parsing, validation messages, ₹ formatting
    formatters.dart              # Indian-grouping TextInputFormatter, compact ₹ (4.5L, 1.2Cr)
    emi_controller.dart          # ChangeNotifier: input state → errors, result, schedule
    theme.dart                   # Light/dark ThemeData + EmiColors ThemeExtension
    emi_calculator.dart          # EmiCalculator widget: responsive composition
    widgets/
      slider_field.dart          # Text field + slider, two-way synced
      result_panel.dart          # EMI hero card, donut + breakdown card, copy action
      donut_chart.dart           # Animated CustomPainter ring
      schedule_card.dart         # Expandable yearly amortisation table
      app_logo.dart              # App mark (CustomPainter), also used for icons
tool/
  generate_icons.dart            # Renders web, Android and iOS icons from AppLogoPainter
android/ ios/ web/               # Platform shells (no platform-specific Dart code)
```

**Design decisions**

- **Layers.** Domain → controller → view. The calculation and validation are plain Dart with no Flutter imports. All the rules about *when* to show errors and results live in `EmiController`. The widgets just render the controller's state, so most behaviour is testable without building any widgets.
- **Controller is optional.** `EmiCalculator(controller: ...)` lets a host screen prefill the calculator (for example from a loan offer) or listen to it. Without a controller the widget creates and disposes its own.
- **Text field is the source of truth; the slider is a shortcut.** A ₹5 Cr home loan can be typed even though the slider stops at ₹1 Cr. The slider just clamps.
- **No state-management package.** For one screen, `ChangeNotifier` is enough. In a larger app the same controller would sit behind Riverpod or Bloc without changes to the widgets.

### Embedding it

```dart
final emi = EmiController(amount: '25,00,000', rate: '8.5', tenure: '20');

EmiCalculator(
  controller: emi,
  onResult: (r) => analytics.log('emi_calculated', {'emi': r?.monthlyEmi}),
);
```

## Run locally

Requires the Flutter stable SDK (built with **3.50**, pinned via `.fvmrc`, so `fvm flutter …` picks it up). Android uses Gradle 9.5 and AGP 9.3 with AGP's built-in Kotlin, so it builds on JDK 17–25.

```bash
flutter pub get
flutter test
```

| Target | Run | Release build |
|---|---|---|
| Web | `flutter run -d chrome` | `flutter build web --release` |
| Android | `flutter run -d <device-id>` (USB debugging on, or an emulator) | `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` |
| iOS | `flutter run -d <device-id>` (simulator or a connected iPhone) | `flutter build ipa` |

`flutter devices` lists the device IDs.

**iOS on a physical iPhone:**
1. Open `ios/Runner.xcworkspace` in Xcode.
2. Select **Runner → Signing & Capabilities**.
3. Choose your Team (a free Apple ID works for development).
4. If Xcode reports that `com.example.emiCalculator` is taken, change the bundle identifier.
5. On the phone, trust the developer certificate under **Settings → General → VPN & Device Management**.

**Android release builds** are signed with the debug key so they install directly. Before publishing to Play, add your own upload keystore and change `applicationId` from `com.example.emi_calculator`.

## Tests: 33 in total

- **`emi_test.dart`:** the formula against known bank-calculator values (₹10 L @ 10 % for 20 yrs → ₹9,650.22); 0 %, 1-month and maximum-limit edge cases; parser, validator and formatter boundaries
- **`emi_controller_test.dart`:**
  - Touched-state errors and change notifications
  - Years ⇄ months conversion and reset
  - Copy-summary text
  - Schedule totals reconcile to the principal and total interest
  - Interest falls every year; partial final year; 0 % interest
- **`emi_calculator_widget_test.dart`:**
  - Live calculation and error display
  - Letter blocking and Indian grouping while typing
  - Slider → field sync; unit switch keeps the same loan
  - Schedule expansion; copy to clipboard with snackbar

## Trade-offs / what I'd add next

- `double` is accurate to the paisa for these ranges. A production lending app would keep integer paise (or a decimal type) end to end.
- Possible additions:
  - Prepayment and step-up EMI scenarios
  - A month-level schedule with CSV/PDF export
  - Comparing two loans side by side
  - Localisation via `intl`
  - Golden tests for the light and dark themes

## Disclosure

I built this with help from an AI coding assistant (Claude Code). I reviewed the design decisions, the validation rules and the tests, and I can walk through any part of the code.

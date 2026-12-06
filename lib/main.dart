import 'package:material_ui/material_ui.dart';

import 'emi_calculator.dart';

void main() => runApp(const EmiApp());

class EmiApp extends StatefulWidget {
  const EmiApp({super.key});

  @override
  State<EmiApp> createState() => _EmiAppState();
}

class _EmiAppState extends State<EmiApp> {
  ThemeMode _mode = ThemeMode.system;

  // Open with a typical personal loan so the first screen shows a result
  // rather than an empty form.
  final _emi = EmiController(amount: '5,00,000', rate: '10.5', tenure: '5');

  @override
  void dispose() {
    _emi.dispose();
    super.dispose();
  }

  void _toggleTheme(Brightness current) => setState(() {
    _mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan EMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mode,
      home: HomePage(controller: _emi, onToggleTheme: _toggleTheme),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.controller,
    required this.onToggleTheme,
  });

  final EmiController controller;
  final ValueChanged<Brightness> onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        body: SafeArea(
          // Number pads on iOS have no "Done" key: tapping outside a field or
          // scrolling dismisses the keyboard instead.
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const AppLogo(size: 44),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Loan EMI Calculator',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Plan your repayments before you borrow',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: brightness == Brightness.dark
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          onPressed: () => onToggleTheme(brightness),
                          icon: Icon(
                            brightness == Brightness.dark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    EmiCalculator(controller: controller),
                    const SizedBox(height: 28),
                    Text(
                      'Figures are indicative, calculated on a reducing balance '
                      'with monthly rest. Actual EMI may vary with lender fees '
                      'and rounding.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

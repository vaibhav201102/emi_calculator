import 'package:material_ui/material_ui.dart';

/// Brand colours that Material's ColorScheme has no slot for, exposed as a
/// ThemeExtension so widgets read `context.emiColors` instead of hard-coding
/// hex values and both light and dark modes stay consistent.
@immutable
class EmiColors extends ThemeExtension<EmiColors> {
  const EmiColors({
    required this.principal,
    required this.interest,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
  });

  final Color principal;
  final Color interest;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;

  static const light = EmiColors(
    principal: Color(0xFF3557F5),
    interest: Color(0xFFFF8A4C),
    heroStart: Color(0xFF2338C9),
    heroEnd: Color(0xFF5B3FD9),
    onHero: Colors.white,
  );

  static const dark = EmiColors(
    principal: Color(0xFF8DA2FF),
    interest: Color(0xFFFFA978),
    heroStart: Color(0xFF2A3A9E),
    heroEnd: Color(0xFF4B2FA8),
    onHero: Colors.white,
  );

  @override
  EmiColors copyWith({
    Color? principal,
    Color? interest,
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
  }) => EmiColors(
    principal: principal ?? this.principal,
    interest: interest ?? this.interest,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    onHero: onHero ?? this.onHero,
  );

  @override
  EmiColors lerp(EmiColors? other, double t) {
    if (other == null) return this;
    return EmiColors(
      principal: Color.lerp(principal, other.principal, t)!,
      interest: Color.lerp(interest, other.interest, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
    );
  }
}

extension EmiThemeX on BuildContext {
  EmiColors get emiColors =>
      Theme.of(this).extension<EmiColors>() ?? EmiColors.light;
}

class AppTheme {
  static const _seed = Color(0xFF3557F5);

  static ThemeData light() => _build(Brightness.light, EmiColors.light);
  static ThemeData dark() => _build(Brightness.dark, EmiColors.dark);

  static ThemeData _build(Brightness b, EmiColors emi) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: b);
    final isDark = b == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: b,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF0F1220)
          : const Color(0xFFF4F6FB),
    );
    return base.copyWith(
      extensions: [emi],
      textTheme: base.textTheme.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? const Color(0xFF181C2E) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF20253A) : const Color(0xFFF1F3FA),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
        inactiveTrackColor: scheme.primary.withValues(alpha: 0.15),
        showValueIndicator: ShowValueIndicator.never,
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}

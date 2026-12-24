import 'package:material_ui/material_ui.dart';

/// Extra accent colours that are not part of [ColorScheme].
@immutable
class AgriPalette extends ThemeExtension<AgriPalette> {
  const AgriPalette({required this.income, required this.expense});

  final Color income;
  final Color expense;

  @override
  AgriPalette copyWith({Color? income, Color? expense}) {
    return AgriPalette(
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }

  @override
  AgriPalette lerp(ThemeExtension<AgriPalette>? other, double t) {
    if (other is! AgriPalette) return this;
    return AgriPalette(
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
    );
  }
}

/// AgriSmart Material 3 light and dark themes built from the Farm palette.
class AppTheme {
  const AppTheme._();

  static const Color forest = Color(0xFF176B45);
  static const Color leaf = Color(0xFF2E9B63);
  static const Color pale = Color(0xFFEAF5ED);
  static const Color ink = Color(0xFF18352A);
  static const Color muted = Color(0xFF6B7D72);
  static const Color page = Color(0xFFF7FAF7);
  static const Color _darkPage = Color(0xFF0D1711);

  static const AgriPalette _lightPalette = AgriPalette(
    income: leaf,
    expense: Color(0xFFB56B38),
  );

  static const AgriPalette _darkPalette = AgriPalette(
    income: Color(0xFF7AD6A5),
    expense: Color(0xFFE7A06B),
  );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: forest,
      onPrimary: Colors.white,
      primaryContainer: pale,
      onPrimaryContainer: ink,
      secondary: leaf,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFD5F2E0),
      onSecondaryContainer: ink,
      surface: Colors.white,
      onSurface: ink,
      onSurfaceVariant: muted,
      outline: const Color(0xFF93A99A),
      outlineVariant: const Color(0xFFD9E5DC),
      error: const Color(0xFFB3261E),
      onError: Colors.white,
    );
    return _build(scheme, page, _lightPalette);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFF7AD6A5),
      onPrimary: const Color(0xFF06301C),
      primaryContainer: const Color(0xFF1D3D2C),
      onPrimaryContainer: const Color(0xFFD8F1E1),
      secondary: const Color(0xFF63C793),
      onSecondary: const Color(0xFF052E1B),
      secondaryContainer: const Color(0xFF244A36),
      onSecondaryContainer: const Color(0xFFD8F1E1),
      surface: const Color(0xFF16241C),
      onSurface: const Color(0xFFE7F2EA),
      onSurfaceVariant: const Color(0xFFA3B8AA),
      outline: const Color(0xFF6B8474),
      outlineVariant: const Color(0xFF2C4135),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
    );
    return _build(scheme, _darkPage, _darkPalette);
  }

  static ThemeData _build(
    ColorScheme scheme,
    Color pageColor,
    AgriPalette palette,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: pageColor,
    );
    final textTheme = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return base.copyWith(
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        backgroundColor: pageColor,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        toolbarHeight: 64,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.75),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline.withValues(alpha: 0.8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: roundedShape,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: roundedShape,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: roundedShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: scheme.outline, width: 1.8),
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
      ),
      segmentedButtonTheme: const SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(
            TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}

/// Shorthand for theme lookups used across the app.
extension AgriThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  AgriPalette get palette =>
      Theme.of(this).extension<AgriPalette>() ?? AppTheme._lightPalette;
}

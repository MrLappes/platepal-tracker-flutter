import 'package:material_ui/material_ui.dart';

/// Identity colors for nutrients, separate from status and progress colors.
class MacroColors extends ThemeExtension<MacroColors> {
  final Color calories;
  final Color protein;
  final Color carbs;
  final Color fat;
  final Color fiber;

  const MacroColors({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  static const light = MacroColors(
    calories: Color(0xFFB45309),
    protein: Color(0xFF15803D),
    carbs: Color(0xFF1D4ED8),
    fat: Color(0xFF946200),
    fiber: Color(0xFF0F766E),
  );

  static const dark = MacroColors(
    calories: Color(0xFFFF9F43),
    protein: Color(0xFF4ADE80),
    carbs: Color(0xFF60A5FA),
    fat: Color(0xFFFBBF24),
    fiber: Color(0xFF2DD4BF),
  );

  /// Returns the active palette, including in widgets using a plain ThemeData.
  static MacroColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<MacroColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  MacroColors copyWith({
    Color? calories,
    Color? protein,
    Color? carbs,
    Color? fat,
    Color? fiber,
  }) => MacroColors(
    calories: calories ?? this.calories,
    protein: protein ?? this.protein,
    carbs: carbs ?? this.carbs,
    fat: fat ?? this.fat,
    fiber: fiber ?? this.fiber,
  );

  @override
  MacroColors lerp(ThemeExtension<MacroColors>? other, double t) {
    if (other is! MacroColors) return this;
    return MacroColors(
      calories: Color.lerp(calories, other.calories, t)!,
      protein: Color.lerp(protein, other.protein, t)!,
      carbs: Color.lerp(carbs, other.carbs, t)!,
      fat: Color.lerp(fat, other.fat, t)!,
      fiber: Color.lerp(fiber, other.fiber, t)!,
    );
  }
}

/// Neutrals and status colours behind the "Midnight kitchen" (dark) and
/// "Cream kitchen" (light) schemes. Every text/status colour here reaches at
/// least 4.5:1 on its own background and card (see test/themes).
class AppPalette {
  const AppPalette._();

  static const Color darkBackground = Color(0xFF0B0A0C);
  static const Color darkCard = Color(0xFF151217);
  static const Color darkText = Color(0xFFF7F2F6);
  static const Color darkBorder = Color(0xFF2A222A);
  static const Color darkOutline = Color(0xFF7A6676);
  static const Color darkPrimary = Color(0xFFFF9FE5);
  static const Color darkSuccess = Color(0xFF8ED6B0);
  static const Color darkWarning = Color(0xFFFFC857);
  static const Color darkError = Color(0xFFFFB4AB);

  static const Color lightBackground = Color(0xFFFFF8F4);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF2B1A2A);
  static const Color lightBorder = Color(0xFFE9DCE2);
  static const Color lightOutline = Color(0xFF8A7486);
  static const Color lightPrimary = Color(0xFFB4307E);
  static const Color lightSuccess = Color(0xFF1F7A55);
  static const Color lightWarning = Color(0xFF946200);
  static const Color lightError = Color(0xFFB3261E);

  /// Text colour for content placed on [background] (a filled button, chip).
  static Color onColor(Color background) {
    const Color dark = Color(0xFF3D0A30);
    const Color light = Color(0xFFFFFFFF);
    return _ratio(background, dark) >= _ratio(background, light) ? dark : light;
  }

  static double _ratio(Color a, Color b) {
    final double la = a.computeLuminance();
    final double lb = b.computeLuminance();
    final double hi = la > lb ? la : lb;
    final double lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }
}

class AppThemeColors {
  final Color primary;
  final Color background;
  final Color card;
  final Color text;
  final Color border;
  final Color notification;
  final Color secondary;
  final Color success;
  final Color warning;
  final Color error;

  const AppThemeColors({
    required this.primary,
    required this.background,
    required this.card,
    required this.text,
    required this.border,
    required this.notification,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.error,
  });
}

class AppTheme {
  final String name;
  final AppThemeColors colors;
  final bool isDark;

  const AppTheme({
    required this.name,
    required this.colors,
    required this.isDark,
  });

  // Create a dark variant of this theme
  AppTheme toDark() {
    if (isDark) return this;

    return AppTheme(
      name: name,
      isDark: true,
      colors: AppThemeColors(
        primary: colors.primary,
        background: AppPalette.darkBackground,
        card: AppPalette.darkCard,
        text: AppPalette.darkText,
        border: AppPalette.darkBorder,
        notification: colors.notification,
        secondary: colors.secondary,
        success: AppPalette.darkSuccess,
        warning: AppPalette.darkWarning,
        error: AppPalette.darkError,
      ),
    );
  }

  // Create a light variant of this theme
  AppTheme toLight() {
    if (!isDark) return this;

    return AppTheme(
      name: name,
      isDark: false,
      colors: AppThemeColors(
        primary: colors.primary,
        background: AppPalette.lightBackground,
        card: AppPalette.lightCard,
        text: AppPalette.lightText,
        border: AppPalette.lightBorder,
        notification: colors.notification,
        secondary: colors.secondary,
        success: AppPalette.lightSuccess,
        warning: AppPalette.lightWarning,
        error: AppPalette.lightError,
      ),
    );
  }

  ThemeData get materialTheme {
    // Input borders carry meaning, so they need 3:1 against the surface; the
    // quieter `colors.border` stays for card hairlines and dividers.
    final Color inputOutline =
        isDark ? AppPalette.darkOutline : AppPalette.lightOutline;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      extensions: [isDark ? MacroColors.dark : MacroColors.light],
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: isDark ? Brightness.dark : Brightness.light,
        surface: colors.card,
        onSurface: colors.text,
        primary: colors.primary,
        secondary: colors.secondary,
        error: colors.error,
        outline: colors.border,
        onPrimary: AppPalette.onColor(colors.primary),
      ),
      scaffoldBackgroundColor: colors.background,
      cardColor: colors.card,
      dividerColor: colors.border,

      // SHARP MODERN TYPOGRAPHY
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: colors.text,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.0,
        ),
        headlineLarge: TextStyle(
          color: colors.text,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: colors.text,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        bodyLarge: TextStyle(color: colors.text, fontSize: 16),
        bodyMedium: TextStyle(
          color: colors.text.withValues(alpha: 0.9),
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          color: colors.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
        labelSmall: TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          fontSize: 10,
          fontFamily: 'monospace',
          color: colors.text.withValues(alpha: 0.7),
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.text,
          fontSize: 22,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),

      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: BorderSide(color: colors.border, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: AppPalette.onColor(colors.primary),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const BeveledRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Filled buttons share the bevelled 4 px shape of the elevated ones; the
      // Material 3 default would make them pill-shaped.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: const BeveledRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.text,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: colors.border, width: 2),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? colors.background : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: inputOutline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: inputOutline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.card,
        selectedItemColor: colors.primary,
        unselectedItemColor: colors.text.withValues(alpha: 0.3),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      tabBarTheme: TabBarThemeData(
        indicatorColor: colors.primary,
        labelColor: colors.primary,
        unselectedLabelColor: colors.text.withValues(alpha: 0.5),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }
}

class AppThemes {
  static const AppTheme light = AppTheme(
    name: 'Light',
    isDark: false,
    colors: AppThemeColors(
      primary: Color(0xFFB4307E),
      background: Color(0xFFFFF8F4),
      card: Color(0xFFFFFFFF),
      text: Color(0xFF2B1A2A),
      border: Color(0xFFE9DCE2),
      notification: Color(0xFFff3b30),
      secondary: Color(0xFF6A5568),
      success: Color(0xFF1F7A55),
      warning: Color(0xFF946200),
      error: Color(0xFFB3261E),
    ),
  );

  static const AppTheme dark = AppTheme(
    name: 'Dark',
    isDark: true,
    colors: AppThemeColors(
      primary: Color(0xFFFF9FE5),
      background: Color(0xFF0B0A0C),
      card: Color(0xFF151217),
      text: Color(0xFFF7F2F6),
      border: Color(0xFF2A222A),
      notification: Color(0xFFff453a),
      secondary: Color(0xFFA38C9E),
      success: Color(0xFF8ED6B0),
      warning: Color(0xFFFFC857),
      error: Color(0xFFFFB4AB),
    ),
  );

  static const AppTheme oceanic = AppTheme(
    name: 'Oceanic',
    isDark: false,
    colors: AppThemeColors(
      primary: Color(0xFF0077BE),
      background: Color(0xFFffffff),
      card: Color(0xFFf0f8ff),
      text: Color(0xFF000000),
      border: Color(0xFFcce7ff),
      notification: Color(0xFFff3b30),
      secondary: Color(0xFF4A90A4),
      success: Color(0xFF1F7A55),
      warning: Color(0xFF946200),
      error: Color(0xFFB3261E),
    ),
  );

  static const AppTheme forest = AppTheme(
    name: 'Forest',
    isDark: false,
    colors: AppThemeColors(
      primary: Color(0xFF1B7A1B),
      background: Color(0xFFffffff),
      card: Color(0xFFf0fff0),
      text: Color(0xFF000000),
      border: Color(0xFFc8e6c8),
      notification: Color(0xFFff3b30),
      secondary: Color(0xFF5D8A5D),
      success: Color(0xFF1F7A55),
      warning: Color(0xFF946200),
      error: Color(0xFFB3261E),
    ),
  );

  static const AppTheme platePal = AppTheme(
    name: 'PlatePal',
    isDark: false,
    colors: AppThemeColors(
      primary: Color(0xFFB4307E),
      background: Color(0xFFF5F5F5),
      card: Color(0xFFffffff),
      text: Color(0xFF5B5B5B),
      border: Color(0xFFe0e0e0),
      notification: Color(0xFFff3b30),
      secondary: Color(0xFF9e6593),
      success: Color(0xFF1F7A55),
      warning: Color(0xFF946200),
      error: Color(0xFFB3261E),
    ),
  );

  static List<AppTheme> get allThemes => [
    light,
    dark,
    oceanic,
    forest,
    platePal,
  ];

  static AppTheme getThemeByName(String name) {
    return allThemes.firstWhere(
      (theme) => theme.name == name,
      orElse: () => dark,
    );
  }
}

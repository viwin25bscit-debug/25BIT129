import 'package:material_ui/material_ui.dart';

/// Material 3 design system for TREVIA built around Forest Green & Leaf Green.
class AppTheme {
  AppTheme._();

  // Brand palette
  static const Color forestGreen = Color(0xFF1B4332);
  static const Color forestGreenLight = Color(0xFF2D6A4F);
  static const Color leafGreen = Color(0xFF52B788);
  static const Color mintMist = Color(0xFFD8F3DC);
  static const Color softSage = Color(0xFFF3F8F4);
  static const Color deepCanopy = Color(0xFF0E1713);
  static const Color canopyCard = Color(0xFF16241E);

  // Semantic aliases kept for backwards compatibility
  static const Color seedColor = forestGreen;
  static const Color accentColor = leafGreen;

  // Layout & shape tokens
  static const double screenPadding = 16.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  static const double chipRadius = 10.0;
  static const double sectionSpacing = 20.0;

  // Nature-inspired accents selectable for trip cards
  static const List<Color> tripPalette = [
    forestGreenLight,
    leafGreen,
    Color(0xFF40916C),
    Color(0xFF2A9D8F),
    Color(0xFF6B8E23),
    Color(0xFF3A5A40),
  ];

  static LinearGradient get heroGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [forestGreen, forestGreenLight, leafGreen],
      );

  static ThemeData get light => _buildTheme(Brightness.light);

  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final baseScheme = ColorScheme.fromSeed(
      seedColor: forestGreen,
      brightness: brightness,
      primary: isDark ? leafGreen : forestGreen,
      secondary: isDark ? const Color(0xFF74C69D) : leafGreen,
      surface: isDark ? deepCanopy : softSage,
    );

    final colorScheme = baseScheme.copyWith(
      primary: isDark ? leafGreen : forestGreen,
      onPrimary: isDark ? deepCanopy : Colors.white,
      primaryContainer: isDark ? forestGreenLight : mintMist,
      onPrimaryContainer: isDark ? mintMist : forestGreen,
      secondary: isDark ? const Color(0xFF74C69D) : forestGreenLight,
      onSecondary: isDark ? deepCanopy : Colors.white,
      secondaryContainer:
          isDark ? const Color(0xFF1F3B2E) : const Color(0xFFE2F2E6),
      onSecondaryContainer: isDark ? mintMist : forestGreen,
      surface: isDark ? deepCanopy : softSage,
      surfaceContainerLowest: isDark ? const Color(0xFF0A110E) : Colors.white,
      surfaceContainerLow: isDark ? const Color(0xFF13201A) : Colors.white,
      surfaceContainer: isDark ? canopyCard : const Color(0xFFECF4EE),
      surfaceContainerHigh:
          isDark ? const Color(0xFF1C2E26) : const Color(0xFFE2EFE5),
      outlineVariant:
          isDark ? const Color(0xFF2B4338) : const Color(0xFFC9DEC9),
    );

    final textTheme = ThemeData(brightness: brightness).textTheme.copyWith(
          headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: colorScheme.onSurface,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: colorScheme.onSurface,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: colorScheme.onSurface,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            height: 1.35,
            color: colorScheme.onSurfaceVariant,
          ),
          labelLarge: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary.withAlpha(150)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.onPrimaryContainer);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorScheme.primary,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: colorScheme.onSurfaceVariant,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        indicatorColor: colorScheme.primary,
        dividerColor: colorScheme.outlineVariant,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
    );
  }
}

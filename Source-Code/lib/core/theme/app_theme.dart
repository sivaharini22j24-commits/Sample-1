import 'package:flutter/material.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';

/// Material 3 light and dark themes tailored for focused learning.
abstract final class AppTheme {
  static const double _cardRadius = 16;
  static const double _controlRadius = 12;

  static final ThemeData light = _buildTheme(
    colorScheme: _lightColorScheme,
    statusColors: SkillStatusColors.light,
    scaffoldBackground: const Color(0xFFF6F8FC),
  );

  static final ThemeData dark = _buildTheme(
    colorScheme: _darkColorScheme,
    statusColors: SkillStatusColors.dark,
    scaffoldBackground: const Color(0xFF0F131C),
  );

  static const _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3554A8),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDCE4FF),
    onPrimaryContainer: Color(0xFF102863),
    secondary: Color(0xFF1F7A73),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFC6F0EC),
    onSecondaryContainer: Color(0xFF063B37),
    tertiary: Color(0xFF9A6012),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFE4B8),
    onTertiaryContainer: Color(0xFF3F2300),
    error: Color(0xFFB43C36),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFADAD7),
    onErrorContainer: Color(0xFF4A120E),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF182033),
    onSurfaceVariant: Color(0xFF525E75),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F6FB),
    surfaceContainer: Color(0xFFECEFF6),
    surfaceContainerHigh: Color(0xFFE4E9F2),
    surfaceContainerHighest: Color(0xFFDCE2EE),
    outline: Color(0xFF7B879E),
    outlineVariant: Color(0xFFDCE2EE),
  );

  static const _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFAFC2FF),
    onPrimary: Color(0xFF122B6B),
    primaryContainer: Color(0xFF263F82),
    onPrimaryContainer: Color(0xFFDCE4FF),
    secondary: Color(0xFF7ED6CE),
    onSecondary: Color(0xFF063B37),
    secondaryContainer: Color(0xFF12544F),
    onSecondaryContainer: Color(0xFFC6F0EC),
    tertiary: Color(0xFFF4C46B),
    onTertiary: Color(0xFF472800),
    tertiaryContainer: Color(0xFF6A3E04),
    onTertiaryContainer: Color(0xFFFFE4B8),
    error: Color(0xFFF2958D),
    onError: Color(0xFF561813),
    errorContainer: Color(0xFF73251F),
    onErrorContainer: Color(0xFFFADAD7),
    surface: Color(0xFF171C28),
    onSurface: Color(0xFFE6EBF5),
    onSurfaceVariant: Color(0xFFA3AFC4),
    surfaceContainerLowest: Color(0xFF0B0E16),
    surfaceContainerLow: Color(0xFF131823),
    surfaceContainer: Color(0xFF1A202E),
    surfaceContainerHigh: Color(0xFF202736),
    surfaceContainerHighest: Color(0xFF2A3346),
    outline: Color(0xFF69768E),
    outlineVariant: Color(0xFF2E374A),
  );

  static TextTheme _buildTextTheme(ColorScheme colors) {
    final base = colors.onSurface;
    final muted = colors.onSurfaceVariant;

    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: base,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: base,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: base,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.1,
        color: base,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: base,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.1,
        color: muted,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: base,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: muted,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.1,
        color: base,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
        color: base,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.2,
        letterSpacing: 0.3,
        color: muted,
      ),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required SkillStatusColors statusColors,
    required Color scaffoldBackground,
  }) {
    final textTheme = _buildTextTheme(colorScheme);
    final checkColor = colorScheme.brightness == Brightness.dark
        ? const Color(0xFF0A3D24)
        : Colors.white;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: <ThemeExtension<dynamic>>[statusColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_controlRadius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_controlRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.primaryContainer,
        side: BorderSide(color: colorScheme.outlineVariant),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        side: BorderSide(color: colorScheme.outline, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return statusColors.understood;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(checkColor),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.primary),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 600),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
        ),
      ),
    );
  }
}

// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

/// Màu thương hiệu / tiện ích dùng chung
class AppColors {
  // Brand (FamilyMart)
  static const Color brandBlue = Color(0xFF0078C8);
  static const Color brandGreen = Color(0xFF00A94F);

  // Gradient nền mặc định của app
  static const Color gradientStart = Color(0xFF4A90E2);
  static const Color gradientEnd = Color(0xFF00BFA5);

  // Neutrals / states
  static const Color success = Color(0xFF00A94F);
  static const Color warning = Color(0xFFFFB300);
  static const Color danger = Color(0xFFE53935);
}

/// Theme chính của ứng dụng
class AppTheme {
  /// Theme sáng (default)
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: _lightScheme,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: const Color(0xFFE4E5F1),
    );

    return base.copyWith(
      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: _lightScheme.surface,
        foregroundColor: _lightScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: _lightScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          side: const BorderSide(color: AppColors.brandBlue, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: TextStyle(color: _lightScheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: _lightScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: _lightScheme.onSurfaceVariant,
        suffixIconColor: _lightScheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _lightScheme.primary, width: 1.6),
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        elevation: 0,
        color: _lightScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),

      // Lists / tiles
      listTileTheme: ListTileThemeData(
        iconColor: _lightScheme.onSurfaceVariant,
        textColor: _lightScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Chips / tags
      chipTheme: ChipThemeData(
        backgroundColor: _lightScheme.surfaceContainerHighest,
        selectedColor: _lightScheme.primaryContainer,
        labelStyle: TextStyle(color: _lightScheme.onSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: _lightScheme.outlineVariant),
      ),

      // Icons / Dividers
      iconTheme: IconThemeData(color: _lightScheme.onSurfaceVariant),
      dividerTheme: DividerThemeData(
        color: _lightScheme.outlineVariant,
        thickness: 1,
        space: 24,
      ),

      // Text
      textTheme: _textTheme(_lightScheme),
    );
  }

  /// Theme tối (tự động áp dụng nếu ThemeMode.dark)
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: _darkScheme,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: const Color(0xFF202124),
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: _darkScheme.surface,
        foregroundColor: _darkScheme.onSurface,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: _darkScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandGreen,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          side: const BorderSide(color: AppColors.brandBlue, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size(48, 44),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: _darkScheme.onSurfaceVariant,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkScheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: TextStyle(color: _darkScheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(
          color: _darkScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: _darkScheme.onSurfaceVariant,
        suffixIconColor: _darkScheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _darkScheme.primary, width: 1.6),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _darkScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: _darkScheme.onSurfaceVariant,
        textColor: _darkScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _darkScheme.surfaceContainerHighest,
        selectedColor: _darkScheme.primaryContainer,
        labelStyle: TextStyle(color: _darkScheme.onSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: _darkScheme.outlineVariant),
      ),
      iconTheme: IconThemeData(color: _darkScheme.onSurfaceVariant),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.brandBlue,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: _darkScheme.outlineVariant,
        thickness: 1,
        space: 24,
      ),

      textTheme: _textTheme(_darkScheme),
    );
  }

  // —— Color Schemes ——
  static final ColorScheme _lightScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brandBlue,
    brightness: Brightness.light,
    primary: AppColors.brandBlue,
    secondary: AppColors.brandGreen,
  );

  static final ColorScheme _darkScheme = ColorScheme.fromSeed(
    seedColor: AppColors.brandBlue,
    brightness: Brightness.dark,
    primary: AppColors.brandBlue,
    secondary: AppColors.brandGreen,
  );

  // —— Typography ——
  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      displayLarge: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineLarge: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
      bodyLarge: TextStyle(color: scheme.onSurface),
      bodyMedium: TextStyle(color: scheme.onSurface),
      bodySmall: TextStyle(color: scheme.onSurfaceVariant),
      labelLarge: const TextStyle(fontWeight: FontWeight.w600),
      labelMedium: const TextStyle(fontWeight: FontWeight.w600),
      labelSmall: const TextStyle(fontWeight: FontWeight.w600),
    );
  }
}

/// Tiện ích: Gradient nền app theo brand (dùng cho Scaffold body)
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
      ),
      child: child,
    );
  }
}

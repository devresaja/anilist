import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Design tokens from the approved Figma file (dark, single theme).
class AppColors {
  AppColors._();

  static const bg = Color(0xFF121314);
  static const surface = Color(0xFF18191B);
  static const surfaceAlt = Color(0xFF202124);
  static const surfaceHigh = Color(0xFF26282B);
  static const border = Color(0xFF2A2C2F);

  static const primary = Color(0xFF3DD8C5);
  static const primaryDeep = Color(0xFF0F7A70);
  static const primarySoft = Color(0xFF14312F);

  static const ink = Color(0xFFF4F4F5);
  static const muted = Color(0xFF8E8A8A);
  static const dim = Color(0xFF5F5C5D);

  static const gold = Color(0xFFFFC857);
  static const danger = Color(0xFFFF5C6C);
  static const success = Color(0xFF4ADE9B);
}

class AppRadius {
  AppRadius._();
  static const card = 16.0;
  static const panel = 24.0;
  static const sheet = 30.0;
  static const pill = 999.0;
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

class AppLayout {
  AppLayout._();

  /// Height of the floating pill in `AppBottomNav` and the minimum gap below
  /// it, so sheets and content can clear it exactly.
  static const bottomNavHeight = 68.0;
  static const bottomNavMinGap = 10.0;

  static double bottomNavInset(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return bottomNavHeight +
        (safeBottom > bottomNavMinGap ? safeBottom : bottomNavMinGap);
  }
}

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'NunitoSans';

  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.bg,
      canvasColor: AppColors.bg,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Color(0xFF08100F),
        secondary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.danger,
      ),
      textTheme: base.textTheme
          .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
          .copyWith(
            headlineMedium: const TextStyle(
              fontSize: 26,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
            titleMedium: const TextStyle(
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w800,
            ),
            bodyMedium: const TextStyle(
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
              color: AppColors.muted,
            ),
            bodySmall: const TextStyle(
              fontSize: 10.5,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyleLight.value,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceAlt,
        contentTextStyle: const TextStyle(color: AppColors.ink, fontSize: 12),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        hintStyle: const TextStyle(
          color: AppColors.dim,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

class SystemUiOverlayStyleLight {
  SystemUiOverlayStyleLight._();
  static const value = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}

import 'package:flutter/material.dart';

import 'app_tokens.dart';
import 'colors.dart';

const _fontFamily = 'Be Vietnam Pro';

/// Reading text uses 1.55 line-height; the textarea overrides to 1.5 to
/// match the prototype's denser input feel (see plan §Radii & spacing).
const double _readingLineHeight = 1.55;

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.brand,
    onPrimary: AppColors.surface,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    outline: AppColors.border,
    error: AppColors.verdictRedFill,
  );

  final textTheme = _textTheme();

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: _fontFamily,
    textTheme: textTheme,
    extensions: const [AppTokens.standard],
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(60),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.surface,
        disabledBackgroundColor: const Color(0xFFD9CFC7),
        disabledForegroundColor: AppColors.surface,
        elevation: 0,
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? AppColors.brandDark.withValues(alpha: 0.12)
              : null,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        foregroundColor: AppColors.brand,
        side: const BorderSide(color: AppColors.borderStrong),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brandDark,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      ).copyWith(
        // Explicit, visible focus affordance — the `border` token is too
        // low-contrast to double as a focus ring (WCAG 2.4.7), so inline
        // text links (header "← Trang chủ", result reference link) get a
        // tinted background + outline on keyboard focus instead.
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? AppColors.brandTint
              : (states.contains(WidgetState.pressed) ? AppColors.brandTint : null),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? const BorderSide(color: AppColors.brandDark, width: 2)
              : null,
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(18),
      hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.brandDark, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.verdictRedFill, width: 1.6),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.verdictRedFill, width: 2),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brand,
      linearTrackColor: Color(0xFFE6DED4),
      circularTrackColor: Color(0xFFE6DED4),
    ),
    focusColor: AppColors.brandDark,
  );
}

TextTheme _textTheme() {
  const base = TextStyle(
    fontFamily: _fontFamily,
    color: AppColors.textPrimary,
    height: _readingLineHeight,
  );
  return const TextTheme(
    // H1 — "Kiểm tra nội dung nghi ngờ"
    headlineMedium: TextStyle(
      fontFamily: _fontFamily,
      fontSize: 30,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      height: 1.25,
      color: AppColors.textPrimary,
    ),
    // Verdict title — 26px/800
    titleLarge: TextStyle(
      fontFamily: _fontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    // Card headings ("Dấu hiệu đáng ngờ" etc.) — 17px/700
    titleMedium: TextStyle(
      fontFamily: _fontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    // Body reading text — 17px/1.55
    bodyLarge: base,
    // Verdict subtitle, helper captions — 15.5px
    bodyMedium: TextStyle(
      fontFamily: _fontFamily,
      fontSize: 15.5,
      height: _readingLineHeight,
      color: AppColors.textMuted,
    ),
    // Char counter, fine print — 13.5px
    bodySmall: TextStyle(
      fontFamily: _fontFamily,
      fontSize: 13.5,
      color: AppColors.textMuted,
    ),
  );
}

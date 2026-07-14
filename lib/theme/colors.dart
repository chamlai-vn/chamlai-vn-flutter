import 'package:flutter/material.dart';

/// Raw hex tokens converted from the design's oklch values (see
/// docs/plans/2026-07-14-001-feat-chatbot-checker-web-app-plan.md).
///
/// `fill` colors are for decorative/large-text use (they clear WCAG's
/// large-text 3:1 bar but not the normal-text 4.5:1 bar). `onTint` colors
/// are darkened variants verified for text and icons placed on the
/// matching pale `tint` background — see the plan's contrast table.
class AppColors {
  AppColors._();

  static const bg = Color(0xFFFCF6EE);
  static const surface = Color(0xFFFFFDF9);
  static const border = Color(0xFFE0D5CC);
  static const borderStrong = Color(0xFF8F8074);
  static const textPrimary = Color(0xFF2C211B);
  static const textMuted = Color(0xFF705F57);

  static const brand = Color(0xFFCE6234);
  static const brandDark = Color(0xFFA24019);
  static const brandTint = Color(0xFFFAE2D8);

  static const verdictRedFill = Color(0xFFCC3336);
  static const verdictRedTint = Color(0xFFFFE0D8);
  static const verdictRedOnTint = Color(0xFFCC3336);

  static const verdictAmberFill = Color(0xFFD79700);
  static const verdictAmberTint = Color(0xFFFDE8C6);
  static const verdictAmberOnTint = Color(0xFF7A5A00);

  static const verdictGreenFill = Color(0xFF4CA259);
  static const verdictGreenTint = Color(0xFFC9F4D7);
  static const verdictGreenOnTint = Color(0xFF1F5E2A);
  static const verdictGreenDot = Color(0xFF5BAE5F);

  /// Over-limit validation banner — a distinct warm-red warning hue, not
  /// the verdict-red palette (verified 7.6:1 text-on-bg).
  static const warningBg = Color(0xFFFFDDD4);
  static const warningIcon = Color(0xFFAC3225);
  static const warningText = Color(0xFF742F25);

  static const cardBodyText = Color(0xFF463A34);
  static const disclaimerLabel = Color(0xFF51453E);
  static const disclaimerBody = Color(0xFF6D6059);
}

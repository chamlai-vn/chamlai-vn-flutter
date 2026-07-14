import 'package:flutter/material.dart';

import 'colors.dart';

/// One verdict's color triple: [fill] for decorative/large-text use,
/// [tint] for the pale card background, [onTint] for text/icons placed
/// on that tint (verified ≥3:1 for large text, ≥4.5:1 where normal-size
/// text uses it — see the plan's contrast table).
@immutable
class VerdictPalette {
  final Color fill;
  final Color tint;
  final Color onTint;

  const VerdictPalette({
    required this.fill,
    required this.tint,
    required this.onTint,
  });
}

/// Design tokens Material's [ColorScheme] has no slot for. Read via
/// `Theme.of(context).extension<AppTokens>()!`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  final Color textMuted;
  final Color brandDark;
  final Color brandTint;
  final Color borderStrong;
  final VerdictPalette red;
  final VerdictPalette amber;
  final VerdictPalette green;

  const AppTokens({
    required this.textMuted,
    required this.brandDark,
    required this.brandTint,
    required this.borderStrong,
    required this.red,
    required this.amber,
    required this.green,
  });

  static const AppTokens standard = AppTokens(
    textMuted: AppColors.textMuted,
    brandDark: AppColors.brandDark,
    brandTint: AppColors.brandTint,
    borderStrong: AppColors.borderStrong,
    red: VerdictPalette(
      fill: AppColors.verdictRedFill,
      tint: AppColors.verdictRedTint,
      onTint: AppColors.verdictRedOnTint,
    ),
    amber: VerdictPalette(
      fill: AppColors.verdictAmberFill,
      tint: AppColors.verdictAmberTint,
      onTint: AppColors.verdictAmberOnTint,
    ),
    green: VerdictPalette(
      fill: AppColors.verdictGreenFill,
      tint: AppColors.verdictGreenTint,
      onTint: AppColors.verdictGreenOnTint,
    ),
  );

  @override
  AppTokens copyWith({
    Color? textMuted,
    Color? brandDark,
    Color? brandTint,
    Color? borderStrong,
    VerdictPalette? red,
    VerdictPalette? amber,
    VerdictPalette? green,
  }) {
    return AppTokens(
      textMuted: textMuted ?? this.textMuted,
      brandDark: brandDark ?? this.brandDark,
      brandTint: brandTint ?? this.brandTint,
      borderStrong: borderStrong ?? this.borderStrong,
      red: red ?? this.red,
      amber: amber ?? this.amber,
      green: green ?? this.green,
    );
  }

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) => this;
}

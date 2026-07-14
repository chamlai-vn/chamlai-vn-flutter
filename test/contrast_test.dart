import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chamlai_vn_flutter/theme/colors.dart';

/// WCAG 2.1 relative-luminance contrast ratio (1:1 to 21:1). See
/// https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
double contrastRatio(Color a, Color b) {
  double linearize(double channel) {
    return channel <= 0.03928 ? channel / 12.92 : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  double luminance(Color c) =>
      0.2126 * linearize(c.r) + 0.7152 * linearize(c.g) + 0.0722 * linearize(c.b);

  final l1 = luminance(a);
  final l2 = luminance(b);
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Golden test for the contrast-corrected token table in
/// docs/plans/2026-07-14-001-feat-chatbot-checker-web-app-plan.md — if a
/// future token edit regresses these ratios, this test catches it
/// instead of it shipping silently (per the plan's Phase 5 AC).
void main() {
  group('WCAG AA — large text (≥3:1): verdict titles on their tint', () {
    test('red onTint on red tint', () {
      expect(contrastRatio(AppColors.verdictRedOnTint, AppColors.verdictRedTint), greaterThanOrEqualTo(3.0));
    });
    test('amber onTint on amber tint', () {
      expect(contrastRatio(AppColors.verdictAmberOnTint, AppColors.verdictAmberTint), greaterThanOrEqualTo(3.0));
    });
    test('green onTint on green tint', () {
      expect(contrastRatio(AppColors.verdictGreenOnTint, AppColors.verdictGreenTint), greaterThanOrEqualTo(3.0));
    });
  });

  group('WCAG AA — normal text (≥4.5:1): subtitles, links, body copy', () {
    test('textMuted (verdict subtitle) on every verdict tint', () {
      for (final tint in [AppColors.verdictRedTint, AppColors.verdictAmberTint, AppColors.verdictGreenTint]) {
        expect(contrastRatio(AppColors.textMuted, tint), greaterThanOrEqualTo(4.5));
      }
    });
    test('textMuted on page background and surface', () {
      expect(contrastRatio(AppColors.textMuted, AppColors.bg), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(AppColors.textMuted, AppColors.surface), greaterThanOrEqualTo(4.5));
    });
    test('brandDark (reference link / focus ring) on surface', () {
      expect(contrastRatio(AppColors.brandDark, AppColors.surface), greaterThanOrEqualTo(4.5));
    });
    test('textPrimary on page background', () {
      expect(contrastRatio(AppColors.textPrimary, AppColors.bg), greaterThanOrEqualTo(4.5));
    });
    test('warningText on warningBg (over-limit banner)', () {
      expect(contrastRatio(AppColors.warningText, AppColors.warningBg), greaterThanOrEqualTo(4.5));
    });
    test('cardBodyText (bullet list items) on surface', () {
      expect(contrastRatio(AppColors.cardBodyText, AppColors.surface), greaterThanOrEqualTo(4.5));
    });
    test('disclaimerBody on page background', () {
      expect(contrastRatio(AppColors.disclaimerBody, AppColors.bg), greaterThanOrEqualTo(4.5));
    });
  });

  group('WCAG AA — non-text UI components (≥3:1)', () {
    test('white glyph on each verdict badge fill (onTint)', () {
      for (final fill in [AppColors.verdictRedOnTint, AppColors.verdictAmberOnTint, AppColors.verdictGreenOnTint]) {
        expect(contrastRatio(Colors.white, fill), greaterThanOrEqualTo(3.0));
      }
    });
    test('borderStrong (interactive boundary) on page background and surface', () {
      expect(contrastRatio(AppColors.borderStrong, AppColors.bg), greaterThanOrEqualTo(3.0));
      expect(contrastRatio(AppColors.borderStrong, AppColors.surface), greaterThanOrEqualTo(3.0));
    });
    test('brandDark focus ring on page background', () {
      expect(contrastRatio(AppColors.brandDark, AppColors.bg), greaterThanOrEqualTo(3.0));
    });
    test('white text on primary submit button (19px/700 = large text)', () {
      expect(contrastRatio(Colors.white, AppColors.brand), greaterThanOrEqualTo(3.0));
    });
  });
}

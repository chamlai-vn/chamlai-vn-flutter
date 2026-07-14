import 'package:flutter/material.dart';

import '../models/analysis_result.dart';
import '../theme/app_tokens.dart';

/// Resolves a [RiskLevel] to its visual style once, so the badge and the
/// result view don't duplicate the same switch. [badgeFill] is the
/// darker `onTint` color (not the vivid `fill`) — verified so a white
/// glyph on top clears WCAG's 3:1 non-text contrast bar for all three
/// verdicts (see the plan's contrast table).
@immutable
class VerdictStyle {
  final Color badgeFill;
  final Color cardTint;
  final Color titleColor;
  final IconData icon;
  final String title;

  const VerdictStyle({
    required this.badgeFill,
    required this.cardTint,
    required this.titleColor,
    required this.icon,
    required this.title,
  });

  static VerdictStyle of(RiskLevel level, AppTokens tokens) {
    switch (level) {
      case RiskLevel.red:
        return VerdictStyle(
          badgeFill: tokens.red.onTint,
          cardTint: tokens.red.tint,
          titleColor: tokens.red.onTint,
          icon: Icons.warning_amber_rounded,
          title: 'Nguy hiểm cao',
        );
      case RiskLevel.yellow:
        return VerdictStyle(
          badgeFill: tokens.amber.onTint,
          cardTint: tokens.amber.tint,
          titleColor: tokens.amber.onTint,
          icon: Icons.error_outline,
          title: 'Cẩn trọng',
        );
      case RiskLevel.green:
        return VerdictStyle(
          badgeFill: tokens.green.onTint,
          cardTint: tokens.green.tint,
          titleColor: tokens.green.onTint,
          icon: Icons.check_circle_outline,
          title: 'An toàn',
        );
    }
  }

  /// Verbatim from `design_handoff/ChamLai Chatbot.dc.html`'s `VERDICT_DATA`
  /// — not in the backend's `AnalysisResult` schema, so this is static
  /// per-verdict copy, not server-driven. The green subtitle already
  /// avoids an absolute safety claim ("không phát hiện... rõ ràng", not
  /// "an toàn 100%"), consistent with the disclaimer's non-certainty
  /// stance — no further softening needed.
  static String subtitle(RiskLevel level) {
    switch (level) {
      case RiskLevel.red:
        return 'Nội dung có nhiều dấu hiệu lừa đảo rõ ràng. Rất cẩn trọng.';
      case RiskLevel.yellow:
        return 'Có vài dấu hiệu đáng ngờ. Nên xác minh lại trước khi hành động.';
      case RiskLevel.green:
        return 'Không phát hiện dấu hiệu lừa đảo rõ ràng trong nội dung này.';
    }
  }
}

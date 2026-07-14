import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The 5-circle abstract-turtle brand mark, reproduced from the exact
/// geometry in `design_handoff/ChamLai Chatbot.dc.html` (viewBox 0 0 40
/// 40) as a [CustomPainter] rather than a bundled SVG asset — the shape
/// is simpler than the SVG-parsing dependency it would pull in, and
/// stays crisp at any device pixel ratio.
class LogoMark extends StatelessWidget {
  final double size;

  const LogoMark({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ChậmLại',
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _LogoMarkPainter()),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 40;
    final shell = Paint()
      ..color = AppColors.brand
      ..style = PaintingStyle.fill;
    final limb = Paint()
      ..color = AppColors.brandDark
      ..style = PaintingStyle.fill;
    final eye = Paint()
      ..color = AppColors.surface
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(21, 22) * scale, 12 * scale, shell);
    canvas.drawCircle(Offset(9, 16) * scale, 5 * scale, limb);
    canvas.drawCircle(Offset(11, 30) * scale, 3.6 * scale, limb);
    canvas.drawCircle(Offset(26, 32) * scale, 3.6 * scale, limb);
    canvas.drawCircle(Offset(17.5, 19) * scale, 1.6 * scale, eye);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/colors.dart';
import 'logo_mark.dart';

final Uri _landingPageUri = Uri.parse('https://chamlai.vn');

/// Header row: logo + wordmark on the left, "← Trang chủ" link back to
/// the marketing landing page on the right. The link gets a padded
/// ≥48px tap target even though its text is small (WCAG 2.5.5).
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              LogoMark(size: 32),
              SizedBox(width: 10),
              Text(
                'ChậmLại',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => launchUrl(_landingPageUri, webOnlyWindowName: '_self'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textMuted,
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            child: const Text('← Trang chủ'),
          ),
        ],
      ),
    );
  }
}

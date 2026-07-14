import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Shared card for "Dấu hiệu đáng ngờ" (red dot) and "Việc nên làm tiếp
/// theo" (green dot) — same shape, parameterized by dot color. The
/// parent hides this card entirely when [items] is empty (e.g. a green
/// verdict with no red flags) rather than rendering a headless card.
class BulletCard extends StatelessWidget {
  final String heading;
  final List<String> items;
  final Color dotColor;

  const BulletCard({
    super.key,
    required this.heading,
    required this.items,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final item in items) ...[
            _Bullet(text: item, dotColor: dotColor),
            if (item != items.last) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  final Color dotColor;

  const _Bullet({required this.text, required this.dotColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16, color: AppColors.cardBodyText),
          ),
        ),
      ],
    );
  }
}

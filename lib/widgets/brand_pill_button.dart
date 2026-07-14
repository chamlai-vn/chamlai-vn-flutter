import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The primary pill button (submit / "Thử lại" / reset). Wraps the themed
/// [FilledButton] with the prototype's colored glow shadow
/// (`box-shadow: 0 8px 24px -8px oklch(0.5 0.14 40 / 0.4)`), which
/// Material elevation can't reproduce on its own — dropped automatically
/// when [onPressed] is null so a disabled button reads as flat.
///
/// Also draws an explicit ≥2px [AppColors.brandDark] focus ring: the
/// `border` token is too low-contrast (1.3–1.4:1) to double as a focus
/// indicator, so keyboard focus can't rely on it (WCAG 2.4.7).
class BrandPillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final FocusNode? focusNode;

  const BrandPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
  });

  @override
  State<BrandPillButton> createState() => _BrandPillButtonState();
}

class _BrandPillButtonState extends State<BrandPillButton> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() => _focused = _focusNode.hasFocus);

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.icon == null
        ? Text(widget.label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 20),
              const SizedBox(width: 8),
              Text(widget.label),
            ],
          );

    final button = FilledButton(
      onPressed: widget.onPressed,
      focusNode: _focusNode,
      child: child,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: _focused ? Border.all(color: AppColors.brandDark, width: 2.5) : null,
        boxShadow: widget.onPressed == null
            ? null
            : [
                BoxShadow(
                  color: AppColors.brandDark.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: -8,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Padding(
        padding: _focused ? const EdgeInsets.all(2.5) : EdgeInsets.zero,
        child: button,
      ),
    );
  }
}

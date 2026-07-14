import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/colors.dart';

const List<String> _steps = [
  'Đang đọc nội dung...',
  'Đang đối chiếu với các kịch bản lừa đảo...',
  'Đang tổng hợp kết quả...',
];

/// Simulated progress over the single one-shot `POST /v1/analyze` call
/// (the backend doesn't stream — see the plan's Key Decisions). Purely
/// presentational: it keeps advancing on its own timer regardless of
/// when the real response arrives; if the response outlasts the
/// animation, the last line simply stays active until the parent swaps
/// this widget out. Announced to screen readers once, politely, on
/// entry — not per rotating line, which would spam a screen reader.
class LoadingView extends StatefulWidget {
  const LoadingView({super.key});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> {
  int _activeStep = 0;
  Timer? _timer;
  bool _announced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_announced) {
      _announced = true;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        SemanticsService.sendAnnouncement(
          View.of(context),
          'Đang kiểm tra',
          TextDirection.ltr,
          assertiveness: Assertiveness.polite,
        );
      });
      if (reduceMotion) {
        _activeStep = _steps.length - 1;
      } else {
        _timer = Timer.periodic(const Duration(milliseconds: 750), (t) {
          if (!mounted) return;
          if (_activeStep >= _steps.length - 1) {
            t.cancel();
            return;
          }
          setState(() => _activeStep++);
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Semantics(
            label: 'Đang kiểm tra',
            liveRegion: true,
            child: reduceMotion
                ? const Icon(Icons.hourglass_top_rounded, size: 40, color: AppColors.brand)
                : const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(strokeWidth: 4),
                  ),
          ),
          const SizedBox(height: 28),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Column(
              children: [
                for (var i = 0; i < _steps.length; i++) ...[
                  _StepRow(
                    label: _steps[i],
                    state: i < _activeStep
                        ? _StepState.done
                        : (i == _activeStep ? _StepState.active : _StepState.pending),
                    animate: !reduceMotion,
                  ),
                  if (i != _steps.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _StepState { pending, active, done }

class _StepRow extends StatelessWidget {
  final String label;
  final _StepState state;
  final bool animate;

  const _StepRow({required this.label, required this.state, required this.animate});

  @override
  Widget build(BuildContext context) {
    final dotColor = switch (state) {
      _StepState.done => AppColors.verdictGreenDot,
      _StepState.active => AppColors.brand,
      _StepState.pending => const Color(0xFFCBBFB6),
    };
    final textColor = state == _StepState.active ? AppColors.textPrimary : AppColors.textMuted;
    final weight = state == _StepState.active ? FontWeight.w700 : FontWeight.w500;

    final dot = animate
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          )
        : Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          );

    final text = Text(label, style: TextStyle(fontSize: 16, color: textColor, fontWeight: weight));

    return Row(
      children: [
        dot,
        const SizedBox(width: 12),
        Expanded(
          child: animate
              ? AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(fontSize: 16, color: textColor, fontWeight: weight),
                  child: Text(label),
                )
              : text,
        ),
      ],
    );
  }
}

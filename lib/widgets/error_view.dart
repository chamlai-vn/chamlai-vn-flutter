import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../models/check_state.dart';
import '../theme/colors.dart';
import 'brand_pill_button.dart';

/// Two copy variants sharing one card layout: [ErrorKind.generic] never
/// blames the user's connection (the fault may well be server-side —
/// see the plan's CORS-opacity finding), [ErrorKind.overload] reassures
/// the user the system is just busy, surfacing [retryAfter] as a
/// concrete wait window when the backend sent one.
class ErrorView extends StatefulWidget {
  final ErrorKind kind;
  final Duration? retryAfter;
  final VoidCallback onRetry;

  const ErrorView({
    super.key,
    required this.kind,
    required this.onRetry,
    this.retryAfter,
  });

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  final _retryFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        _title,
        TextDirection.ltr,
        assertiveness: Assertiveness.assertive,
      );
      _retryFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _retryFocusNode.dispose();
    super.dispose();
  }

  String get _title =>
      widget.kind == ErrorKind.overload ? 'Hệ thống đang bận' : 'Đã có lỗi xảy ra';

  String get _body {
    if (widget.kind == ErrorKind.overload) {
      final mins = widget.retryAfter?.inMinutes;
      final window = (mins != null && mins > 0) ? 'khoảng $mins phút' : 'ít phút';
      return 'Hiện có quá nhiều người đang sử dụng. Vui lòng thử lại sau $window.';
    }
    return 'Rất tiếc, chúng tôi chưa kiểm tra được nội dung này. '
        'Nội dung của bạn vẫn còn đây — bạn hãy thử lại nhé.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.brandTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.kind == ErrorKind.overload
                  ? Icons.hourglass_top_rounded
                  : Icons.wifi_off_rounded,
              color: AppColors.brandDark,
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              _title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              _body,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.textMuted, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          BrandPillButton(
            label: 'Thử lại',
            onPressed: widget.onRetry,
            focusNode: _retryFocusNode,
          ),
        ],
      ),
    );
  }
}

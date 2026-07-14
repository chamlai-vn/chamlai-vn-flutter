import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../theme/colors.dart';
import 'brand_pill_button.dart';

const int _maxChars = 5000;

/// Idle/input state: textarea, char counter, over-limit banner, submit.
/// Validation is trim-first (whitespace-only never enables submit or
/// reaches the backend) and counts Unicode code points via
/// `text.runes.length` to match the backend's rune-based `max=5000`
/// cap — not `String.length` (UTF-16 code units), which would
/// disagree with the server at the boundary for combining marks/emoji.
class IdleView extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;

  const IdleView({super.key, required this.controller, required this.onSubmit});

  @override
  State<IdleView> createState() => _IdleViewState();
}

class _IdleViewState extends State<IdleView> {
  final _fieldFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _fieldFocusNode.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  int get _charCount => widget.controller.text.runes.length;
  bool get _overLimit => _charCount > _maxChars;
  bool get _canSubmit => widget.controller.text.trim().isNotEmpty && !_overLimit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Kiểm tra nội dung nghi ngờ',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.2, height: 1.25),
        ),
        const SizedBox(height: 8),
        const Text(
          'Dán tin nhắn, hợp đồng, hoặc lời mời bạn nhận được. Chúng tôi sẽ giúp bạn kiểm tra miễn phí.',
          style: TextStyle(fontSize: 17, color: AppColors.textMuted),
        ),
        const SizedBox(height: 20),
        if (_overLimit) ...[
          _OverLimitBanner(charCount: _charCount, maxChars: _maxChars),
          const SizedBox(height: 20),
        ],
        Semantics(
          textField: true,
          label: 'Nội dung cần kiểm tra',
          child: TextField(
            controller: widget.controller,
            focusNode: _fieldFocusNode,
            minLines: 7,
            maxLines: null,
            style: const TextStyle(fontSize: 17, height: 1.5, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Dán tin nhắn, hợp đồng, hoặc lời mời bạn nhận được...',
              enabledBorder: _overLimit
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.verdictRedFill, width: 1.6),
                    )
                  : null,
            ),
            textInputAction: TextInputAction.newline,
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Semantics(
            liveRegion: true,
            child: Text(
              '$_charCount/$_maxChars',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: _overLimit ? AppColors.warningIcon : AppColors.textMuted,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          enabled: _canSubmit,
          child: BrandPillButton(
            label: 'Kiểm tra',
            onPressed: _canSubmit ? widget.onSubmit : null,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Không cần đăng nhập · Nội dung không được lưu trữ',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _OverLimitBanner extends StatefulWidget {
  final int charCount;
  final int maxChars;

  const _OverLimitBanner({required this.charCount, required this.maxChars});

  @override
  State<_OverLimitBanner> createState() => _OverLimitBannerState();
}

class _OverLimitBannerState extends State<_OverLimitBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Nội dung quá dài, tối đa 5.000 ký tự',
        TextDirection.ltr,
        assertiveness: Assertiveness.assertive,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.error_outline, size: 20, color: AppColors.warningIcon),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Nội dung quá dài (tối đa 5.000 ký tự). Vui lòng rút gọn bớt.',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.warningText),
            ),
          ),
        ],
      ),
    );
  }
}

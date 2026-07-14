import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/analysis_result.dart';
import '../theme/app_tokens.dart';
import '../theme/colors.dart';
import 'brand_pill_button.dart';
import 'bullet_card.dart';
import 'sources_card.dart';
import 'verdict_style.dart';

final Uri _referencePdfUri = Uri.parse(
  'https://drive.google.com/file/d/1Qd_GPf77fIQ7gXKZMnJwdO1VKWm-P__D/view',
);

const String _disclaimerBody =
    'Kết quả do AI phân tích, chỉ mang tính tham khảo, không khẳng định '
    '100% và không kết luận về một cá nhân/tổ chức cụ thể. Nếu nghi ngờ, '
    'hãy liên hệ cơ quan chức năng.';

class ResultView extends StatefulWidget {
  final AnalysisResult data;
  final VoidCallback onReset;

  const ResultView({super.key, required this.data, required this.onReset});

  @override
  State<ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<ResultView> {
  final _titleFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final style = VerdictStyle.of(widget.data.riskLevel, _tokens);
      SemanticsService.sendAnnouncement(
        View.of(context),
        style.title,
        TextDirection.ltr,
        assertiveness: Assertiveness.assertive,
      );
      _titleFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _titleFocusNode.dispose();
    super.dispose();
  }

  AppTokens get _tokens => Theme.of(context).extension<AppTokens>()!;

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;
    final style = VerdictStyle.of(widget.data.riskLevel, tokens);
    final subtitle = VerdictStyle.subtitle(widget.data.riskLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _VerdictCard(style: style, subtitle: subtitle, titleFocusNode: _titleFocusNode),
        const SizedBox(height: 24),
        BulletCard(
          heading: 'Dấu hiệu đáng ngờ',
          items: widget.data.redFlags,
          dotColor: AppColors.verdictRedFill,
        ),
        if (widget.data.redFlags.isNotEmpty) const SizedBox(height: 24),
        SourcesCard(sources: widget.data.sources),
        if (widget.data.sources.isNotEmpty) const SizedBox(height: 24),
        BulletCard(
          heading: 'Việc nên làm tiếp theo',
          items: widget.data.recommendedActions,
          dotColor: AppColors.verdictGreenDot,
        ),
        const SizedBox(height: 24),
        _ReferenceLink(),
        const SizedBox(height: 24),
        const _DisclaimerBox(),
        const SizedBox(height: 24),
        BrandPillButton(label: 'Kiểm tra nội dung khác', onPressed: widget.onReset),
      ],
    );
  }
}

class _VerdictCard extends StatelessWidget {
  final VerdictStyle style;
  final String subtitle;
  final FocusNode titleFocusNode;

  const _VerdictCard({
    required this.style,
    required this.subtitle,
    required this.titleFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: style.cardTint,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: style.badgeFill, shape: BoxShape.circle),
            child: Icon(style.icon, color: AppColors.surface, size: 34),
          ),
          const SizedBox(height: 14),
          Focus(
            focusNode: titleFocusNode,
            child: Semantics(
              header: true,
              child: Text(
                style.title,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: style.titleColor),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceLink extends StatelessWidget {
  const _ReferenceLink();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        link: true,
        label: 'Tìm hiểu thêm về các hình thức lừa đảo phổ biến, mở tab mới',
        child: TextButton(
          onPressed: () => launchUrl(
            _referencePdfUri,
            webOnlyWindowName: '_blank',
            mode: LaunchMode.externalApplication,
          ),
          child: const ExcludeSemantics(
            child: Text(
              'Tìm hiểu thêm về các hình thức lừa đảo phổ biến →',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}

class _DisclaimerBox extends StatelessWidget {
  const _DisclaimerBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Lưu ý',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.disclaimerLabel,
            ),
          ),
          SizedBox(height: 6),
          Text(
            _disclaimerBody,
            style: TextStyle(fontSize: 14, color: AppColors.disclaimerBody, height: 1.5),
          ),
        ],
      ),
    );
  }
}

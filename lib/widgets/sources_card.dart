import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/analysis_result.dart';
import '../theme/colors.dart';

/// Card listing the articles the backend cited to support its verdict.
/// Hidden entirely when the backend returns no sources, matching
/// [BulletCard]'s empty-state behavior.
class SourcesCard extends StatelessWidget {
  final List<Source> sources;

  const SourcesCard({super.key, required this.sources});

  @override
  Widget build(BuildContext context) {
    if (sources.isEmpty) return const SizedBox.shrink();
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
          Text('Nguồn tham khảo', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final source in sources) ...[
            _SourceLink(source: source),
            if (source != sources.last) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SourceLink extends StatelessWidget {
  final Source source;

  const _SourceLink({required this.source});

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(source.url);
    final host = (uri != null && uri.host.isNotEmpty) ? uri.host : source.url;
    final label = source.title.isNotEmpty ? source.title : host;

    return Semantics(
      link: true,
      label: '$label, mở tab mới',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: uri == null
            ? null
            : () => launchUrl(
                  uri,
                  webOnlyWindowName: '_blank',
                  mode: LaunchMode.externalApplication,
                ),
        child: ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.link, size: 18, color: AppColors.brand),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandDark,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.brandDark,
                      ),
                    ),
                    if (host != label) ...[
                      const SizedBox(height: 2),
                      Text(
                        host,
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

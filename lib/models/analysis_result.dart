/// Risk levels the backend can return (`internal/scam/analyzer/type.go`).
enum RiskLevel { red, yellow, green }

class Source {
  final String title;
  final String url;

  const Source({required this.title, required this.url});

  factory Source.fromJson(Map<String, dynamic> json) {
    return Source(
      title: json['title'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }
}

/// Mirrors the backend's `AnalysisResult` (POST /v1/analyze response).
///
/// `fromJson` is defensive by design: an unknown `risk_level` or a
/// malformed body must surface as a [FormatException] so
/// `AnalyzeService` routes it into the single generic-error bucket
/// instead of crashing or rendering a broken result (see the plan's
/// SpecFlow findings #3/#4).
class AnalysisResult {
  final RiskLevel riskLevel;
  final List<String> redFlags;
  final List<String> matchedPatterns;
  final List<Source> sources;
  final List<String> recommendedActions;
  final String disclaimer;

  const AnalysisResult({
    required this.riskLevel,
    required this.redFlags,
    required this.matchedPatterns,
    required this.sources,
    required this.recommendedActions,
    required this.disclaimer,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final level = _parseRiskLevel(json['risk_level']);
    return AnalysisResult(
      riskLevel: level,
      redFlags: _stringList(json['red_flags']),
      matchedPatterns: _stringList(json['matched_patterns']),
      sources: (json['sources'] as List<dynamic>? ?? const [])
          .map((e) => Source.fromJson(e as Map<String, dynamic>))
          .toList(),
      recommendedActions: _stringList(json['recommended_actions']),
      disclaimer: json['disclaimer'] as String? ?? '',
    );
  }

  static RiskLevel _parseRiskLevel(Object? value) {
    switch (value) {
      case 'red':
        return RiskLevel.red;
      case 'yellow':
        return RiskLevel.yellow;
      case 'green':
        return RiskLevel.green;
      default:
        throw FormatException('unknown risk_level: $value');
    }
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }
}

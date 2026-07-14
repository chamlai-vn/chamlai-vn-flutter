import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/analysis_result.dart';
import '../models/check_state.dart';
import 'api_config.dart';

/// Thrown for every failure mode `AnalyzeService.analyze` can produce.
/// The UI only ever sees this — never a raw status code — so no
/// unmapped error can reach the user (see the plan's System-Wide Impact
/// / Error propagation section).
class AnalyzeException implements Exception {
  final ErrorKind kind;
  final Duration? retryAfter;

  AnalyzeException(this.kind, {this.retryAfter});
}

/// Single choke point wrapping `POST /v1/analyze`. Deliberately avoids
/// `dart:io` (`SocketException`, `HttpDate`) — neither compiles for the
/// Flutter Web target. On web, a CORS-blocked request and a genuinely
/// unreachable server are indistinguishable (both surface as
/// `http.ClientException`) — both correctly land in [ErrorKind.generic]
/// without any special-casing.
class AnalyzeService {
  AnalyzeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _timeout = Duration(seconds: 30);

  Future<AnalysisResult> analyze(String text) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/analyze');
    try {
      final res = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(_timeout);

      if (res.statusCode == 429 || res.statusCode == 503) {
        throw AnalyzeException(
          ErrorKind.overload,
          retryAfter: _parseRetryAfter(res.headers['retry-after']),
        );
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw AnalyzeException(ErrorKind.generic);
      }

      final decoded = jsonDecode(res.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('unexpected response shape');
      }
      return AnalysisResult.fromJson(decoded);
    } on AnalyzeException {
      rethrow;
    } on TimeoutException {
      throw AnalyzeException(ErrorKind.generic);
    } on http.ClientException {
      throw AnalyzeException(ErrorKind.generic);
    } on FormatException {
      throw AnalyzeException(ErrorKind.generic);
    }
  }

  /// The backend sends `Retry-After` as delta-seconds (see
  /// `chamlai-vn-backend/internal/api/v1/analyze/analyze.go`), never an
  /// HTTP-date, so a plain int parse covers the real case without
  /// pulling in `dart:io`'s web-incompatible `HttpDate`.
  static Duration? _parseRetryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds == null) return null;
    return Duration(seconds: seconds);
  }
}

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chamlai_vn_flutter/models/check_state.dart';
import 'package:chamlai_vn_flutter/services/analyze_service.dart';

AnalyzeService _serviceReturning(http.Response response) {
  return AnalyzeService(client: MockClient((_) async => response));
}

void main() {
  group('AnalyzeService error mapping', () {
    test('200 with a valid body returns AnalysisResult', () async {
      final service = _serviceReturning(http.Response(
        jsonEncode({
          'risk_level': 'red',
          'red_flags': ['a'],
          'matched_patterns': [],
          'sources': [],
          'recommended_actions': ['b'],
          'disclaimer': 'x',
        }),
        200,
      ));
      final result = await service.analyze('hello');
      expect(result.redFlags, ['a']);
    });

    test('429 maps to overload and parses Retry-After delta-seconds', () async {
      final service = _serviceReturning(
        http.Response('', 429, headers: {'retry-after': '120'}),
      );
      await expectLater(
        service.analyze('hello'),
        throwsA(isA<AnalyzeException>()
            .having((e) => e.kind, 'kind', ErrorKind.overload)
            .having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 120))),
      );
    });

    test('503 maps to overload (server-busy, not connectivity)', () async {
      final service = _serviceReturning(http.Response('', 503));
      await expectLater(
        service.analyze('hello'),
        throwsA(isA<AnalyzeException>().having((e) => e.kind, 'kind', ErrorKind.overload)),
      );
    });

    for (final status in [400, 500]) {
      test('$status maps to generic', () async {
        final service = _serviceReturning(http.Response('', status));
        await expectLater(
          service.analyze('hello'),
          throwsA(isA<AnalyzeException>().having((e) => e.kind, 'kind', ErrorKind.generic)),
        );
      });
    }

    test('unknown risk_level maps to generic, not a crash', () async {
      final service = _serviceReturning(http.Response(
        jsonEncode({
          'risk_level': 'purple',
          'red_flags': [],
          'matched_patterns': [],
          'sources': [],
          'recommended_actions': [],
          'disclaimer': '',
        }),
        200,
      ));
      await expectLater(
        service.analyze('hello'),
        throwsA(isA<AnalyzeException>().having((e) => e.kind, 'kind', ErrorKind.generic)),
      );
    });

    test('non-JSON 200 body (e.g. a proxy error page) maps to generic', () async {
      final service = _serviceReturning(http.Response('<html>oops</html>', 200));
      await expectLater(
        service.analyze('hello'),
        throwsA(isA<AnalyzeException>().having((e) => e.kind, 'kind', ErrorKind.generic)),
      );
    });

    test('null red_flags/recommended_actions default to empty lists', () async {
      final service = _serviceReturning(http.Response(
        jsonEncode({
          'risk_level': 'green',
          'red_flags': null,
          'matched_patterns': null,
          'sources': null,
          'recommended_actions': null,
          'disclaimer': '',
        }),
        200,
      ));
      final result = await service.analyze('hello');
      expect(result.redFlags, isEmpty);
      expect(result.recommendedActions, isEmpty);
    });
  });
}

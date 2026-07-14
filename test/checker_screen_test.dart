import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:chamlai_vn_flutter/screens/checker_screen.dart';
import 'package:chamlai_vn_flutter/services/analyze_service.dart';
import 'package:chamlai_vn_flutter/theme/app_theme.dart';

Widget _wrap(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _jsonHeaders = {'content-type': 'application/json'};

/// A submit tap only reads the enabled/disabled state from the frame at
/// the moment it fires, so every test must let the post-`enterText`
/// rebuild land (`pump()`) before tapping — otherwise the button is
/// still disabled and the tap silently no-ops.
Future<void> _enterAndSubmit(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.byType(FilledButton));
  await tester.pump();
}

void main() {
  testWidgets('full flow: submit -> loading -> result (red verdict)', (tester) async {
    final service = AnalyzeService(
      client: MockClient((_) async {
        // Artificial delay past the 250ms show-delay so the loading UI
        // actually renders instead of the fast-response path.
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return http.Response(
          jsonEncode({
            'risk_level': 'red',
            'red_flags': ['Yêu cầu chuyển tiền trước'],
            'matched_patterns': [],
            'sources': [],
            'recommended_actions': ['Không chuyển tiền'],
            'disclaimer': '',
          }),
          200,
          headers: _jsonHeaders,
        );
      }),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    await _enterAndSubmit(tester, 'Chúc mừng bạn trúng thưởng, chuyển phí ngay');

    // Still within the 250ms show-delay: no loading UI yet.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Past the show-delay: loading UI appears.
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Đang đọc nội dung...'), findsOneWidget);

    // Past the mock's response delay and the minimum display floor.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Nguy hiểm cao'), findsOneWidget);
    expect(find.text('Yêu cầu chuyển tiền trước'), findsOneWidget);
    expect(find.text('Không chuyển tiền'), findsOneWidget);
  });

  testWidgets('red verdict with sources renders the sources card', (tester) async {
    final service = AnalyzeService(
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'risk_level': 'red',
              'red_flags': ['Yêu cầu chuyển tiền trước'],
              'matched_patterns': [],
              'sources': [
                {
                  'title': 'Cảnh báo chiêu trò lừa đảo trúng thưởng',
                  'url': 'https://vnexpress.net/canh-bao-lua-dao',
                },
              ],
              'recommended_actions': ['Không chuyển tiền'],
              'disclaimer': '',
            }),
            200,
            headers: _jsonHeaders,
          )),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    await _enterAndSubmit(tester, 'Chúc mừng bạn trúng thưởng, chuyển phí ngay');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Nguồn tham khảo'), findsOneWidget);
    expect(find.text('Cảnh báo chiêu trò lừa đảo trúng thưởng'), findsOneWidget);
    expect(find.text('vnexpress.net'), findsOneWidget);
  });

  testWidgets('green verdict with empty red_flags hides that card', (tester) async {
    final service = AnalyzeService(
      client: MockClient((_) async => http.Response(
            jsonEncode({
              'risk_level': 'green',
              'red_flags': [],
              'matched_patterns': [],
              'sources': [],
              'recommended_actions': ['Vẫn nên giữ cảnh giác'],
              'disclaimer': '',
            }),
            200,
            headers: _jsonHeaders,
          )),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    await _enterAndSubmit(tester, 'Nội dung bình thường');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300)); // drain the race loser's stray timer

    expect(find.text('An toàn'), findsOneWidget);
    expect(find.text('Dấu hiệu đáng ngờ'), findsNothing);
    expect(find.text('Nguồn tham khảo'), findsNothing);
    expect(find.text('Việc nên làm tiếp theo'), findsOneWidget);
  });

  testWidgets('network failure -> generic error -> retry preserves text', (tester) async {
    final service = AnalyzeService(
      client: MockClient((_) async => throw http.ClientException('Failed to fetch')),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    const text = 'Nội dung cần giữ lại sau khi lỗi';
    await _enterAndSubmit(tester, text);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Đã có lỗi xảy ra'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text(text), findsOneWidget);
  });

  testWidgets('429 response -> overload error variant', (tester) async {
    final service = AnalyzeService(
      client: MockClient(
        (_) async => http.Response('', 429, headers: {...(_jsonHeaders), 'retry-after': '60'}),
      ),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    await _enterAndSubmit(tester, 'Nội dung bất kỳ');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Hệ thống đang bận'), findsOneWidget);
  });

  testWidgets('double-tap submit issues only one request', (tester) async {
    var callCount = 0;
    final service = AnalyzeService(
      client: MockClient((_) async {
        callCount++;
        // Without a delay the mock resolves within the same microtask
        // flush as the first tap, so by the time the second tap fires the
        // request is no longer "in flight" from the app's perspective —
        // this delay keeps it in flight long enough for the guard to
        // matter, matching a real (non-instant) network round-trip.
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return http.Response(
          jsonEncode({
            'risk_level': 'green',
            'red_flags': [],
            'matched_patterns': [],
            'sources': [],
            'recommended_actions': [],
            'disclaimer': '',
          }),
          200,
          headers: _jsonHeaders,
        );
      }),
    );

    await tester.pumpWidget(_wrap(CheckerScreen(service: service)));
    await tester.enterText(find.byType(TextField), 'Nội dung kiểm tra');
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton)); // rapid second tap, still in-flight
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(callCount, 1);
  });
}

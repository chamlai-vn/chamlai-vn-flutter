import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chamlai_vn_flutter/theme/app_theme.dart';
import 'package:chamlai_vn_flutter/widgets/idle_view.dart';

Widget _wrap(Widget child) {
  // Matches how CheckerScreen actually hosts IdleView — a scrollable
  // column, not a bare unconstrained Scaffold body.
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('submit is disabled when the field is empty', (tester) async {
    final controller = TextEditingController();
    var tapped = false;
    await tester.pumpWidget(
      _wrap(IdleView(controller: controller, onSubmit: () => tapped = true)),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(tapped, isFalse);
  });

  testWidgets('submit stays disabled for whitespace-only input', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(_wrap(IdleView(controller: controller, onSubmit: () {})));

    controller.text = '   \n  ';
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('submit enables once non-whitespace text is entered', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(_wrap(IdleView(controller: controller, onSubmit: () {})));

    controller.text = 'Xin chào';
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('over-limit text shows the banner and disables submit', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(_wrap(IdleView(controller: controller, onSubmit: () {})));

    controller.text = 'a' * 5001;
    await tester.pump();

    expect(find.textContaining('quá dài'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('char counter uses rune count, not UTF-16 length', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(_wrap(IdleView(controller: controller, onSubmit: () {})));

    // Vietnamese text with precomposed diacritics — runes.length should
    // equal the visible character count, matching the backend's
    // rune-based cap.
    controller.text = 'Chậm Lại';
    await tester.pump();

    expect(find.text('${'Chậm Lại'.runes.length}/5000'), findsOneWidget);
  });
}

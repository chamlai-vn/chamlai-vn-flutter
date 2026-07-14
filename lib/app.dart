import 'package:flutter/material.dart';

import 'screens/checker_screen.dart';
import 'theme/app_theme.dart';

class ChamLaiApp extends StatelessWidget {
  const ChamLaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChậmLại — Kiểm tra nội dung nghi ngờ',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('vi'),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            // Elderly users often run OS-level font scaling; clamp so it
            // never breaks the 640px column layout while still growing.
            textScaler: mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 1.6),
          ),
          child: child!,
        );
      },
      home: const CheckerScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/shared/widgets/section_header.dart';

ThemeData _theme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFCCAF2C),
      brightness: Brightness.dark,
    ),
  );
}

void main() {
  testWidgets('renders the title and fires the see-more action', (
    tester,
  ) async {
    var tapped = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: SectionHeader(title: 'أخبار رائجة', onAction: () => tapped++),
        ),
      ),
    );

    expect(find.text('أخبار رائجة'), findsOneWidget);
    expect(find.text('رؤية المزيد'), findsOneWidget);

    await tester.tap(find.text('رؤية المزيد'));
    expect(tapped, 1);
  });

  testWidgets('hides the action when no callback is provided', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(body: SectionHeader(title: 'عروض')),
      ),
    );

    expect(find.text('عروض'), findsOneWidget);
    expect(find.text('عرض المزيد'), findsNothing);
  });
}

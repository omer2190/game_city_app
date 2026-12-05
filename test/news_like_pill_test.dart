import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/modules/news/widgets/news_like_pill.dart';

ThemeData _theme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFCCAF2C),
    brightness: Brightness.dark,
  ),
);

/// Background of the pill itself.
Color _pillColor(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byType(NewsLikePill),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (container.decoration as BoxDecoration).color!;
}

Color _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color!;

Color _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

Future<void> _pump(
  WidgetTester tester, {
  required bool liked,
  required int count,
  VoidCallback? onTap,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: _theme(),
      home: Scaffold(
        body: Center(
          child: NewsLikePill(liked: liked, count: count, onTap: onTap),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('icon, counter and label share one colour when not liked', (
    tester,
  ) async {
    final cs = _theme().colorScheme;
    await _pump(tester, liked: false, count: 12);

    final icon = _iconColor(tester, Icons.thumb_up_alt_outlined);
    final count = _textColor(tester, '12');
    final label = _textColor(tester, 'أعجبني');

    expect(icon, cs.onSurfaceVariant);
    expect(count, icon, reason: 'counter colour differs from the icon');
    expect(label, icon, reason: 'label colour differs from the icon');
    // No accent colour leaks into the unliked state.
    expect(count, isNot(cs.primary));
  });

  testWidgets('icon, counter and label share the accent colour when liked', (
    tester,
  ) async {
    final cs = _theme().colorScheme;
    await _pump(tester, liked: true, count: 1200);

    final icon = _iconColor(tester, Icons.thumb_up_alt_rounded);
    final count = _textColor(tester, '1.2 ألف');
    final label = _textColor(tester, 'أعجبني');

    expect(icon, cs.primary);
    expect(count, icon, reason: 'counter colour differs from the icon');
    expect(label, icon, reason: 'label colour differs from the icon');
  });

  testWidgets('the pill is tinted with the same accent when liked', (
    tester,
  ) async {
    final cs = _theme().colorScheme;

    await _pump(tester, liked: false, count: 3);
    final unliked = _pillColor(tester);
    expect(unliked, cs.onSurface.withValues(alpha: NewsLikePill.idleFillAlpha));

    await _pump(tester, liked: true, count: 3);
    final liked = _pillColor(tester);
    expect(liked, cs.primary.withValues(alpha: NewsLikePill.likedFillAlpha));
    expect(liked, isNot(unliked));
  });

  testWidgets('the whole pill is tappable', (tester) async {
    var taps = 0;
    await _pump(tester, liked: false, count: 0, onTap: () => taps++);

    await tester.tap(find.byType(NewsLikePill));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('counts above a thousand are compacted', (tester) async {
    await _pump(tester, liked: false, count: 1240);
    expect(find.text('1.2 ألف'), findsOneWidget);

    await _pump(tester, liked: false, count: 15000);
    expect(find.text('15 ألف'), findsOneWidget);

    await _pump(tester, liked: false, count: 999);
    expect(find.text('999'), findsOneWidget);
  });
}

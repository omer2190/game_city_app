import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/news_model.dart';
import 'package:game_city_app/modules/bases/widgets/trending_news_section.dart';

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

List<News> _newsItems(int count) {
  return List.generate(
    count,
    (i) => News(
      id: 'n$i',
      title: 'خبر رقم $i',
      contentNew: 'محتوى الخبر',
      images: const [],
      createdAt: DateTime(2026, 1, i + 1),
    ),
  );
}

void main() {
  testWidgets('lays out one hero news above two compact news cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: TrendingNewsSection(news: _newsItems(5), onSeeMore: () {}),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(TrendingNewsCard), findsNWidgets(3));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('trending-news-hero')),
        matching: find.byType(TrendingNewsCard),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('trending-news-row-2')),
        matching: find.byType(TrendingNewsCard),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('caps the section at one hero plus two compact news', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: TrendingNewsSection(news: _newsItems(8)),
          ),
        ),
      ),
    );

    expect(
      find.byType(TrendingNewsCard),
      findsNWidgets(TrendingNewsSection.maxItems),
    );
  });

  testWidgets('renders nothing when there are no news', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: const Scaffold(body: TrendingNewsSection(news: <News>[])),
      ),
    );

    expect(find.byType(TrendingNewsCard), findsNothing);
  });
}

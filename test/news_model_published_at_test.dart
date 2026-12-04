import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/news_model.dart';

void main() {
  group('News.publishedAt', () {
    test('parses the source publish date from the API payload', () {
      final news = News.fromJson({
        '_id': 'n1',
        'title': 'خبر',
        'publishedAt': '2026-11-20T09:15:00.000Z',
        'createdAt': '2026-11-28T00:00:00.000Z',
        'updatedAt': '2026-11-28T00:00:00.000Z',
      });

      expect(news.publishedAt, isNotNull);
      expect(news.publishedAt!.toUtc().day, 20);
      // Falls back only when the field is missing.
      expect(news.createdAt, isNotNull);
    });

    test('stays null on older records so createdAt can be used', () {
      final news = News.fromJson({
        '_id': 'n2',
        'title': 'خبر قديم',
        'createdAt': '2026-11-28T00:00:00.000Z',
      });

      expect(news.publishedAt, isNull);
      expect(news.createdAt, isNotNull);
    });

    test('ignores malformed values instead of throwing', () {
      final news = News.fromJson({
        '_id': 'n3',
        'title': 'خبر',
        'publishedAt': 'not-a-date',
      });

      expect(news.publishedAt, isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/news_model.dart';
import 'package:game_city_app/modules/news/controllers/news_controller.dart';

News _news(String id, {DateTime? createdAt}) =>
    News(id: id, title: 'News $id', createdAt: createdAt);

void main() {
  group('NewsFeedState', () {
    test('append skips duplicate ids across pages', () {
      final state = NewsFeedState(feed: 'forYou');

      final first = state.append([_news('a'), _news('b')]);
      final second = state.append([_news('b'), _news('c')]);

      expect(first, 2);
      expect(second, 1);
      expect(state.items.map((n) => n.id), ['a', 'b', 'c']);
    });

    test('reset clears items, ids and pagination', () {
      final state = NewsFeedState(feed: 'explore')..append([_news('a')]);
      state.page.value = 3;
      state.total.value = 40;
      state.isLoaded.value = true;

      state.reset();

      expect(state.isEmpty, isTrue);
      expect(state.seenIds, isEmpty);
      expect(state.page.value, 0);
      expect(state.total.value, 0);
      expect(state.isLoaded.value, isFalse);
      expect(state.hasMore.value, isTrue);
    });

    test('two feeds keep independent items and pages', () {
      final forYou = NewsFeedState(feed: 'forYou')..append([_news('a')]);
      final explore = NewsFeedState(feed: 'explore')..append([_news('b')]);
      forYou.page.value = 2;

      expect(forYou.items.single.id, 'a');
      expect(explore.items.single.id, 'b');
      expect(explore.page.value, 0);
      expect(forYou.seenIds.contains('b'), isFalse);
    });
  });

  group('NewsMatch', () {
    test('parses the backend match payload', () {
      final news = News.fromJson({
        '_id': 'n1',
        'title': 'GTA V news',
        'match': {
          'gameIds': ['g1'],
          'gameTitles': ['Grand Theft Auto V'],
          'genres': ['Action'],
          'score': 4,
          'reasonKey': 'play_now',
        },
      });

      expect(news.match, isNotNull);
      expect(news.match!.primaryGameTitle, 'Grand Theft Auto V');
      expect(news.match!.reasonKey, 'play_now');
      expect(news.match!.reasonLabel, 'تلعبها الآن');
      expect(news.match!.hasContent, isTrue);
    });

    test('missing match stays null for explore items', () {
      final news = News.fromJson({'_id': 'n2', 'title': 'Other news'});

      expect(news.match, isNull);
    });

    test('reason label falls back to the genre', () {
      const match = NewsMatch(genres: ['RPG'], reasonKey: 'genre');

      expect(match.reasonLabel, 'RPG');
      expect(match.primaryGameTitle, isNull);
    });
  });
}

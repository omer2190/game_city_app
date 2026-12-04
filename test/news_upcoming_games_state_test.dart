import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/modules/news/controllers/news_controller.dart';

Game _game(String id, {String? title}) =>
    Game(id: id, title: title ?? 'Game $id');

void main() {
  group('UpcomingGamesState', () {
    test('append skips duplicate ids across pages', () {
      final state = UpcomingGamesState();

      final first = state.append([_game('a'), _game('b')]);
      final second = state.append([_game('b'), _game('c')]);

      expect(first, 2);
      expect(second, 1);
      expect(state.items.map((g) => g.id), ['a', 'b', 'c']);
    });

    test('append keeps games without an id', () {
      final state = UpcomingGamesState()
        ..append([Game(title: 'No id'), Game(title: 'Still no id')]);

      expect(state.items, hasLength(2));
      expect(state.items.map((g) => g.title), ['No id', 'Still no id']);
    });

    test('reset clears items, ids and pagination', () {
      final state = UpcomingGamesState()..append([_game('a')]);
      state.page.value = 2;
      state.total.value = 45;
      state.isLoaded.value = true;
      state.hasMore.value = false;

      state.reset();

      expect(state.isEmpty, isTrue);
      expect(state.seenIds, isEmpty);
      expect(state.page.value, 0);
      expect(state.total.value, 0);
      expect(state.isLoaded.value, isFalse);
      expect(state.hasMore.value, isTrue);
    });

    test('news and upcoming feeds keep independent pages', () {
      final news = NewsFeedState(feed: 'explore');
      final upcoming = UpcomingGamesState();

      upcoming.page.value = 3;

      expect(news.page.value, 0);
      expect(upcoming.page.value, 3);
      expect(upcoming.seenIds.contains('a'), isFalse);
    });
  });
}

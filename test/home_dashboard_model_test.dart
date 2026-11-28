import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/home_dashboard_model.dart';

Map<String, dynamic> _game(String id, String title) => {
  '_id': id,
  'title': title,
  'image': 'https://example.com/$id.jpg',
  'genres': ['Action'],
  'platforms': ['PC'],
  'slug': title.toLowerCase(),
};

Map<String, dynamic> _news(String id, String title) => {
  '_id': id,
  'title': title,
  'contentNew': 'content',
  'images': ['https://example.com/news.jpg'],
  'createdAt': '2026-01-01T00:00:00.000Z',
  'newsType': {'_id': 't1', 'title': 'أخبار'},
};

void main() {
  group('HomeDashboardModel', () {
    test('parses the new dashboard sections', () {
      final model = HomeDashboardModel.fromJson({
        'advertisements': [
          {'_id': 'a1', 'imageUrl': 'https://example.com/ad.jpg'},
        ],
        'trendingNews': List.generate(5, (i) => _news('n$i', 'خبر $i')),
        'latestFreeGames': [_game('g1', 'Free 1')],
        'discountedGames': [_game('g2', 'Deal 1')],
        'suggestedGames': [_game('g3', 'Suggestion 1')],
        'playersWaiting': [
          {
            'user': {
              '_id': 'u1',
              'userName': 'haide0014',
              'firstName': 'Haider',
              'lastName': 'Banna',
              'userImage': ['https://example.com/u1.jpg'],
            },
            'game': _game('g4', 'Shared Game'),
            'sharedGamesCount': 3,
          },
        ],
      });

      expect(model.advertisements, hasLength(1));
      expect(model.trendingNews, hasLength(5));
      expect(model.latestNews, hasLength(5));
      expect(model.latestFreeGames!.single.title, 'Free 1');
      expect(model.discountedGames!.single.title, 'Deal 1');
      expect(model.suggestedGames!.single.title, 'Suggestion 1');
      expect(model.playersWaiting, hasLength(1));
      expect(model.playersWaiting!.single.sharedGamesCount, 3);
      expect(model.playersWaiting!.single.user!.fullName, 'Haider Banna');
      expect(model.playersWaiting!.single.game!.title, 'Shared Game');
      // Legacy alias mirrors the new section.
      expect(model.randomMatchmakers!.single.sharedGamesCount, 3);
    });

    test('falls back to legacy keys for older servers', () {
      final model = HomeDashboardModel.fromJson({
        'latestNews': [_news('n1', 'قديم')],
        'randomMatchmakers': [
          {'_id': 'u2', 'userName': 'legacy'},
        ],
      });

      expect(model.trendingNews, hasLength(1));
      expect(model.trendingNews!.single.title, 'قديم');
      expect(model.playersWaiting, hasLength(1));
      expect(model.playersWaiting!.single.user!.userName, 'legacy');
      expect(model.playersWaiting!.single.game, isNull);
    });
  });

  group('PlayersWaitingResponse', () {
    test('parses items and pagination metadata', () {
      final response = PlayersWaitingResponse.fromJson({
        'items': [
          {
            'user': {'_id': 'u1', 'userName': 'p1'},
            'game': _game('g1', 'Game'),
            'sharedGamesCount': 2,
          },
        ],
        'page': 2,
        'limit': 12,
        'total': 25,
        'totalPages': 3,
      });

      expect(response.items, hasLength(1));
      expect(response.items.single.sharedGamesCount, 2);
      expect(response.page, 2);
      expect(response.limit, 12);
      expect(response.total, 25);
      expect(response.totalPages, 3);
    });
  });
}

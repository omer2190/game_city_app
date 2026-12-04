import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/game_section_model.dart';

void main() {
  group('GameSection.fromJson', () {
    test('parses metadata and nested games', () {
      final section = GameSection.fromJson({
        'id': 'sec-1',
        'title': 'أفضل ألعاب الأكشن',
        'kind': 'genre',
        'presetKey': null,
        'order': 3,
        'displayLimit': 6,
        'showSeeAll': true,
        'seeAllTitle': 'كل ألعاب الأكشن',
        'games': [
          {'_id': 'g1', 'title': 'Game One'},
          {'_id': 'g2', 'title': 'Game Two'},
        ],
      });

      expect(section.id, 'sec-1');
      expect(section.title, 'أفضل ألعاب الأكشن');
      expect(section.kind, 'genre');
      expect(section.order, 3);
      expect(section.displayLimit, 6);
      expect(section.showSeeAll, isTrue);
      expect(section.hasMoreAction, isTrue);
      expect(section.games.map((game) => game.id), ['g1', 'g2']);
    });

    test('falls back to _id and the section title for see-all', () {
      final section = GameSection.fromJson({
        '_id': 'mongo-id',
        'title': 'عليها تخفيض',
        'kind': 'preset',
        'presetKey': 'discountedGames',
      });

      expect(section.id, 'mongo-id');
      expect(section.seeAllTitle, isEmpty);
      expect(section.resolvedSeeAllTitle, 'عليها تخفيض');
      expect(section.games, isEmpty);
      expect(section.showSeeAll, isTrue);
    });

    test('tolerates missing optional fields', () {
      final section = GameSection.fromJson({'title': 'قائمة'});

      expect(section.id, isEmpty);
      expect(section.kind, 'preset');
      expect(section.displayLimit, 10);
      expect(section.order, 0);
      expect(section.games, isEmpty);
    });
  });
}

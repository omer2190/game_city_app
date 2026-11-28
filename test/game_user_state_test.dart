import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/game_model.dart';

void main() {
  group('GameUserState', () {
    test('parses the backend userState payload', () {
      final state = GameUserState.fromJson({
        'inPlayNow': true,
        'inWishlist': true,
        'liked': false,
        'completed': true,
      });

      expect(state.inPlayNow, isTrue);
      expect(state.inWishlist, isTrue);
      expect(state.liked, isFalse);
      expect(state.completed, isTrue);
      expect(state.hasAny, isTrue);
      expect(state.isEmpty, isFalse);
    });

    test('defaults to empty for missing or invalid input', () {
      expect(GameUserState.fromJson(null).isEmpty, isTrue);
      expect(GameUserState.fromJson('nope').isEmpty, isTrue);
      expect(GameUserState.fromJson(const {}).isEmpty, isTrue);
      expect(GameUserState.empty.isEmpty, isTrue);
    });

    test('copyWith only changes the requested flag', () {
      const base = GameUserState(inPlayNow: true);
      final next = base.copyWith(liked: true);

      expect(next.inPlayNow, isTrue);
      expect(next.liked, isTrue);
      expect(next.inWishlist, isFalse);
      expect(next.completed, isFalse);
    });

    test('round-trips through toJson', () {
      const state = GameUserState(
        inPlayNow: true,
        inWishlist: false,
        liked: true,
        completed: true,
      );

      final parsed = GameUserState.fromJson(state.toJson());

      expect(parsed.inPlayNow, isTrue);
      expect(parsed.inWishlist, isFalse);
      expect(parsed.liked, isTrue);
      expect(parsed.completed, isTrue);
    });
  });

  group('Game membership helpers', () {
    test('exposes userState through getters', () {
      final game = Game.fromJson({
        '_id': 'g1',
        'title': 'Test Game',
        'userState': {'inWishlist': true, 'completed': true},
      });

      expect(game.id, 'g1');
      expect(game.isInWishlist, isTrue);
      expect(game.isCompleted, isTrue);
      expect(game.isLiked, isFalse);
      expect(game.isInPlayNow, isFalse);
    });

    test('is empty when the payload has no userState', () {
      final game = Game.fromJson({'_id': 'g2', 'title': 'Anonymous'});

      expect(game.userState?.isEmpty ?? true, isTrue);
      expect(game.isInPlayNow, isFalse);
      expect(game.isInWishlist, isFalse);
      expect(game.isLiked, isFalse);
      expect(game.isCompleted, isFalse);
    });

    test('copyWithUserState replaces only the membership state', () {
      final game = Game.fromJson({
        '_id': 'g3',
        'title': 'Keep Me',
        'userState': {'inWishlist': true},
      });

      final updated = game.copyWithUserState(
        const GameUserState(inPlayNow: true),
      );

      expect(updated.id, 'g3');
      expect(updated.title, 'Keep Me');
      expect(updated.isInPlayNow, isTrue);
      expect(updated.isInWishlist, isFalse);
    });
  });
}

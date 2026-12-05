import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/modules/game_coming_soon/widgets/coming_soon_footer.dart';
import 'package:game_city_app/shared/widgets/game_card.dart';
import 'package:game_city_app/shared/widgets/game_state_badges.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget card) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: SizedBox(width: 150, height: 220, child: card)),
        ),
      ),
    );
  }

  Game paidGame({String title = 'Test Game'}) => Game(
    id: 'g1',
    title: title,
    deal: GameDeal(price: 9.99, regularPrice: 19.99, cut: 50),
  );

  /// Looks for an icon inside the membership chips only: the cover fallback
  /// draws a gamepad icon too.
  Finder chipIcon(IconData icon) => find.descendant(
    of: find.byType(GameStateBadges),
    matching: find.byIcon(icon),
  );

  group('GameCard', () {
    testWidgets('compact mode keeps the original poster look', (tester) async {
      const title = 'Test Game';
      final game = Game(id: 'g1', title: title, rating: 4.5);

      await pumpCard(tester, GameCard(game: game));

      // Rating chip only — no price and no deal badge.
      expect(find.text('4.5'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.textContaining(r'$'), findsNothing);
      expect(find.textContaining('خصم'), findsNothing);

      // Without an image the cover fallback draws the title (3 lines), not the
      // 2-line info overlay.
      expect(tester.widget<Text>(find.text(title)).maxLines, 3);
    });

    testWidgets('rich mode draws title, price and deal badge', (tester) async {
      await pumpCard(
        tester,
        GameCard(
          game: paidGame(),
          showTitle: true,
          showPrice: true,
          showDealBadge: true,
        ),
      );

      expect(find.text('Test Game'), findsOneWidget);
      expect(find.text(r'$9.99'), findsOneWidget);
      expect(find.text(r'$19.99'), findsOneWidget);
      expect(find.text('خصم 50%'), findsOneWidget);
    });

    testWidgets('footer is rendered under the poster', (tester) async {
      await pumpCard(
        tester,
        GameCard(game: paidGame(), footer: const Text('FOOTER')),
      );

      expect(find.text('FOOTER'), findsOneWidget);
    });

    testWidgets('stateOverride draws membership chips without Get', (
      tester,
    ) async {
      await pumpCard(
        tester,
        GameCard(
          game: paidGame(),
          stateOverride: const GameUserState(
            inPlayNow: true,
            inWishlist: true,
            liked: true,
          ),
        ),
      );

      expect(chipIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(chipIcon(Icons.favorite), findsOneWidget);
      expect(chipIcon(Icons.check_circle_rounded), findsOneWidget);
      // Only the flags that are on are drawn.
      expect(chipIcon(Icons.sports_esports_rounded), findsNothing);
    });

    testWidgets('a single flag draws a single chip', (tester) async {
      await pumpCard(
        tester,
        GameCard(
          game: paidGame(),
          stateOverride: const GameUserState(inWishlist: true),
        ),
      );

      expect(chipIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(chipIcon(Icons.favorite), findsNothing);
      expect(chipIcon(Icons.check_circle_rounded), findsNothing);
      expect(chipIcon(Icons.sports_esports_rounded), findsNothing);
    });

    testWidgets('rich mode draws the membership chips too', (tester) async {
      // Regression: rich cards (games list, catalogue, coming soon, news)
      // computed `hasBadges` but never rendered it, so the same game showed
      // its lists on the home shelves and nowhere else.
      await pumpCard(
        tester,
        GameCard(
          game: paidGame(),
          showTitle: true,
          showPrice: true,
          showDealBadge: true,
          stateOverride: const GameUserState(inPlayNow: true, inWishlist: true),
        ),
      );

      expect(chipIcon(Icons.bookmark_rounded), findsOneWidget);
      expect(chipIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(chipIcon(Icons.favorite), findsNothing);
      expect(chipIcon(Icons.sports_esports_rounded), findsNothing);
    });

    testWidgets('rich mode shows the rating when available', (tester) async {
      final game = Game(
        id: 'g3',
        title: 'Rated Game',
        rating: 4.3,
        deal: GameDeal(price: 9.99, regularPrice: 19.99, cut: 50),
      );

      await pumpCard(
        tester,
        GameCard(
          game: game,
          showTitle: true,
          showPrice: true,
          showDealBadge: true,
        ),
      );

      expect(find.text('4.3'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('rich mode falls back to the internal rating', (tester) async {
      final game = Game(
        id: 'g4',
        title: 'User rated',
        internalRating: 3.7,
        deal: GameDeal(price: 9.99, regularPrice: 19.99, cut: 50),
      );

      await pumpCard(
        tester,
        GameCard(game: game, showTitle: true, showPrice: true),
      );

      expect(find.text('3.7'), findsOneWidget);
    });

    testWidgets('hides the rating when the game has none', (tester) async {
      await pumpCard(
        tester,
        GameCard(
          game: Game(id: 'g2', title: 'No rating'),
        ),
      );

      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.text('0.0'), findsNothing);
    });

    testWidgets('actions are tappable', (tester) async {
      var tapped = false;

      await pumpCard(
        tester,
        GameCard(
          game: paidGame(),
          actions: [
            GameCardActionButton(
              icon: Icons.add_circle_outline,
              onTap: () => tapped = true,
            ),
          ],
        ),
      );

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      expect(tapped, isTrue);
    });

    testWidgets('coming-soon footer fits the calendar card', (tester) async {
      final game = Game(
        id: 'c1',
        title: 'Upcoming Game',
        status: 'coming_soon',
        released: DateTime.now()
            .add(const Duration(days: 10, hours: 1))
            .toIso8601String(),
        platforms: const ['PC', 'PS5', 'Xbox'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 165,
                height: 165 / 0.52,
                child: GameCard(
                  game: game,
                  borderRadius: 16,
                  showDealBadge: true,
                  showRating: false,
                  footer: ComingSoonFooter(game: game),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('دقائق'), findsOneWidget);
      expect(find.text('قريباً'), findsOneWidget);
      expect(find.text('متبقي 10 أيام'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('remaining days chip shows only for upcoming games', (
      tester,
    ) async {
      final upcoming = Game(
        id: 'u1',
        title: 'Upcoming',
        status: 'coming_soon',
        released: DateTime.now()
            .add(const Duration(days: 3, hours: 2))
            .toIso8601String(),
      );
      final released = Game(
        id: 'r1',
        title: 'Released',
        status: 'released',
        released: DateTime.now()
            .subtract(const Duration(days: 30))
            .toIso8601String(),
      );

      await pumpCard(tester, GameCard(game: upcoming));
      expect(find.text('متبقي 3 أيام'), findsOneWidget);

      await pumpCard(tester, GameCard(game: released));
      expect(find.textContaining('متبقي'), findsNothing);

      await pumpCard(
        tester,
        GameCard(game: upcoming, showRemainingDays: false),
      );
      expect(find.textContaining('متبقي'), findsNothing);
    });
  });
}

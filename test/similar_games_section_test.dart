import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/modules/games/widgets/similar_games_section.dart';
import 'package:game_city_app/routes/app_routes.dart';
import 'package:game_city_app/shared/widgets/game_card.dart';

void main() {
  // The similar-games row lives inside the game details page, so tapping one
  // of its cards pushes the *same* route again. GetX skips that navigation by
  // default (`preventDuplicates: true`), which used to make the cards dead.
  group('SimilarGamesSection', () {
    late Game related;

    setUp(() {
      related = Game(id: 'related-1', title: 'Related Game', rating: 4.2);
    });

    Widget buildApp() {
      return GetMaterialApp(
        initialRoute: AppRoutes.gameDetails,
        getPages: [
          GetPage(
            name: AppRoutes.gameDetails,
            page: () {
              final args = Get.arguments;
              final gameId = args is Map ? args['gameId']?.toString() : null;

              // First details page: render the similar-games row.
              if (gameId == null || gameId.isEmpty) {
                return Scaffold(
                  body: SingleChildScrollView(
                    child: SimilarGamesSection(games: [related]),
                  ),
                );
              }

              // Any page pushed by tapping a similar card.
              return Scaffold(body: Text('details-$gameId'));
            },
          ),
        ],
      );
    }

    testWidgets('tapping a similar card opens its details page', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(SimilarGamesSection), findsOneWidget);
      expect(find.text('details-related-1'), findsNothing);

      await tester.tap(find.byType(GameCard));
      await tester.pumpAndSettle();

      // The navigation is not suppressed even though the target route equals
      // the route we are already on.
      expect(find.text('details-related-1'), findsOneWidget);
    });

    testWidgets('a card without an id does not navigate', (tester) async {
      related = Game(title: 'No Id Game', rating: 3.9);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(GameCard));
      await tester.pumpAndSettle();

      expect(find.textContaining('details-'), findsNothing);
      expect(find.byType(SimilarGamesSection), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/data/models/home_dashboard_model.dart';
import 'package:game_city_app/modules/bases/widgets/player_waiting_card.dart';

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

void main() {
  testWidgets('shows the player identity and reacts to taps', (tester) async {
    var tapped = 0;

    final entry = MatchmakerUser(
      user: RandomUser(
        id: 'u1',
        firstName: 'Haider',
        lastName: 'Banna',
        userName: 'haide0014',
      ),
      game: Game(id: 'g1', title: 'Elden Ring'),
      sharedGamesCount: 2,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 190,
              child: PlayerWaitingCard(entry: entry, onTap: () => tapped++),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Haider Banna'), findsOneWidget);
    expect(find.text('@haide0014'), findsOneWidget);
    // No cover image in the fixture → the fallback shows the game title.
    expect(find.text('Elden Ring'), findsOneWidget);

    await tester.tap(find.byType(PlayerWaitingCard));
    expect(tapped, 1);
  });

  testWidgets('falls back to a label when the shared game is missing', (
    tester,
  ) async {
    final entry = MatchmakerUser(
      user: RandomUser(userName: 'solo_player'),
      sharedGamesCount: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 190,
              child: PlayerWaitingCard(entry: entry),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('solo_player'), findsOneWidget);
    expect(find.text('لعبة مشتركة'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/modules/profile/widgets/profile_default_cover.dart';
import 'package:game_city_app/shared/widgets/safe_cached_avatar.dart';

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

Widget _host(Widget child) {
  return MaterialApp(
    theme: _theme(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('SafeCachedAvatar fallback', () {
    testWidgets('shows initials when the user has no picture', (tester) async {
      await tester.pumpWidget(
        _host(
          SafeCachedAvatar(
            user: UserModel(firstName: 'Haider', lastName: 'Banna'),
            radius: 44,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('HB'), findsOneWidget);
    });

    testWidgets('ignores empty image URLs', (tester) async {
      await tester.pumpWidget(
        _host(
          SafeCachedAvatar(
            user: UserModel(
              firstName: 'Sara',
              lastName: 'Ali',
              userImage: ['', '   '],
            ),
            radius: 30,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('SA'), findsOneWidget);
    });

    testWidgets('falls back to the username initial', (tester) async {
      await tester.pumpWidget(
        _host(
          SafeCachedAvatar(user: UserModel(userName: 'haide0014'), radius: 30),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('H'), findsOneWidget);
    });

    testWidgets('shows a player icon when there is no name at all', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(SafeCachedAvatar(user: UserModel(), radius: 30)),
      );

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.sports_esports_rounded), findsOneWidget);
    });

    testWidgets('renders without a user (guest)', (tester) async {
      await tester.pumpWidget(
        _host(const SafeCachedAvatar(user: null, radius: 22)),
      );

      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.sports_esports_rounded), findsOneWidget);
    });
  });

  group('ProfileDefaultCover', () {
    testWidgets('renders the branded cover with the app name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme(),
          home: const Scaffold(
            body: SizedBox(
              width: 400,
              height: 470,
              child: ProfileDefaultCover(),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Gaming City'), findsOneWidget);
    });

    testWidgets('can hide the brand watermark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme(),
          home: const Scaffold(
            body: SizedBox(
              width: 300,
              height: 200,
              child: ProfileDefaultCover(showBrand: false),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Gaming City'), findsNothing);
    });
  });
}

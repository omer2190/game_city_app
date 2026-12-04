import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/modules/auth/controllers/auth_controller.dart';
import 'package:game_city_app/modules/profile/widgets/edit_profile_bottom_sheet.dart';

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
  testWidgets('gender selector renders on a Material surface', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: EditProfileBottomSheet(
            user: const {
              'firstName': 'Haider',
              'lastName': 'Banna',
              'userProfile': {'bio': 'لاعب محترف'},
            },
            authController: AuthController(),
          ),
        ),
      ),
    );

    // Regression: the radio tiles used to sit inside a decorated (coloured)
    // Container, which triggered the framework's "ListTile ... invisible"
    // assertion for every tile. They now live on a Material surface.
    expect(tester.takeException(), isNull);
    expect(find.byType(RadioListTile<String>), findsNWidgets(2));

    // The bio field is prefilled from userProfile.bio.
    expect(find.text('لاعب محترف'), findsOneWidget);

    await tester.tap(find.text('أنثى'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

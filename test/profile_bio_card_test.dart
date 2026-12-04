import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/modules/profile/widgets/hero/profile_bio_card.dart';

const _longBio =
    'لاعب شغوف بألعاب المغامرات والاستراتيجية، أقضي معظم وقتي في استكشاف '
    'عوالم جديدة مع أصدقائي، وأحب مشاركة اللحظات الممتعة وتجربة الألعاب '
    'الجماعية. أتابع كل جديد في عالم الألعاب وأحرص على تطوير مهاراتي باستمرار.';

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

Widget _wrap(
  Widget child, {
  double width = 340,
  double? height,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return MaterialApp(
    theme: _theme(),
    home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('short bio renders without an expand toggle', (tester) async {
    await tester.pumpWidget(_wrap(const ProfileBioCard(bio: 'لاعب محترف')));

    expect(find.byKey(const Key('profile_bio_card')), findsOneWidget);
    expect(find.text('لاعب محترف'), findsOneWidget);
    expect(find.byKey(const Key('profile_bio_toggle')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long bio collapses to 3 lines and expands on tap', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const ProfileBioCard(bio: _longBio)));

    Text bioText() =>
        tester.widget<Text>(find.byKey(const Key('profile_bio_text')));

    expect(bioText().maxLines, 3);
    expect(find.byKey(const Key('profile_bio_toggle')), findsOneWidget);
    expect(find.text('عرض المزيد'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_bio_toggle')));
    await tester.pumpAndSettle();

    expect(bioText().maxLines, isNull);
    expect(find.text('عرض أقل'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('profile_bio_toggle')));
    await tester.pumpAndSettle();

    expect(bioText().maxLines, 3);
    expect(find.text('عرض المزيد'), findsOneWidget);
  });

  testWidgets('expanded state resets when the bio changes', (tester) async {
    await tester.pumpWidget(_wrap(const ProfileBioCard(bio: _longBio)));
    await tester.tap(find.byKey(const Key('profile_bio_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('عرض أقل'), findsOneWidget);

    await tester.pumpWidget(_wrap(const ProfileBioCard(bio: '$_longBio!')));

    expect(find.text('عرض المزيد'), findsOneWidget);
  });

  testWidgets('empty bio without an editor renders nothing', (tester) async {
    await tester.pumpWidget(
      _wrap(const ProfileBioCard(bio: '   ', onEdit: null)),
    );

    expect(find.byKey(const Key('profile_bio_card')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty bio with an editor shows the add call to action', (
    tester,
  ) async {
    var edits = 0;

    await tester.pumpWidget(
      _wrap(ProfileBioCard(bio: null, onEdit: () => edits++)),
    );

    expect(find.byKey(const Key('profile_bio_card')), findsOneWidget);
    expect(find.text('أضف نبذة عنك...'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_bio_card')));
    await tester.pumpAndSettle();

    expect(edits, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('read-only bio shows no edit affordance', (tester) async {
    await tester.pumpWidget(_wrap(const ProfileBioCard(bio: _longBio)));

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byKey(const Key('profile_bio_toggle')), findsOneWidget);
  });

  testWidgets('owner bio exposes the inline edit button', (tester) async {
    var edits = 0;

    await tester.pumpWidget(
      _wrap(ProfileBioCard(bio: 'لاعب محترف', onEdit: () => edits++)),
    );

    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(edits, 1);
  });

  testWidgets('survives RTL with a large text scaler in a tight box', (
    tester,
  ) async {
    // The card is always hosted by a scrollable hero, so give it a scrollable
    // (bounded) viewport instead of an unconstrained column.
    await tester.pumpWidget(
      _wrap(
        const SingleChildScrollView(
          child: ProfileBioCard(bio: _longBio, onEdit: _noop),
        ),
        width: 240,
        height: 150,
        textScaler: const TextScaler.linear(1.3),
      ),
    );

    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byKey(const Key('profile_bio_toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_bio_toggle')));
    await tester.pumpAndSettle();

    expect(find.text('عرض أقل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/data/models/profile_stats_model.dart';
import 'package:game_city_app/modules/profile/widgets/desktop_banner.dart';
import 'package:game_city_app/modules/profile/widgets/hero/profile_hero_actions.dart';
import 'package:game_city_app/modules/profile/widgets/hero/profile_hero_header.dart';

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

const _stats = ProfileStats(
  friendsCount: 254,
  messagesCount: 1234,
  playHours: 87.5,
  xp: 30,
  xpTarget: 100,
  levelName: 'BRONZE',
);

Widget _actions() {
  return ProfileHeroActionRow(
    start: [
      ProfileGlassIconButton(
        icon: Icons.arrow_back_rounded,
        matchTextDirection: true,
        onTap: () {},
      ),
      ProfileGlassIconButton(
        icon: Icons.bolt_rounded,
        color: const Color(0xFFCCAF2C),
        onTap: () {},
      ),
    ],
    end: [
      ProfileGlassIconButton(icon: Icons.settings_rounded, onTap: () {}),
      ProfileGlassIconButton(icon: Icons.edit_outlined, onTap: () {}),
      ProfileGlassIconButton(icon: Icons.ios_share_rounded, onTap: () {}),
    ],
  );
}

Widget _avatar() {
  return Container(
    width: 88,
    height: 88,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0xFF4E008C),
    ),
    child: const Icon(Icons.person, color: Colors.white, size: 40),
  );
}

void main() {
  testWidgets('ProfileHeroHeader lays out expanded and collapsed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(414, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ProfileHeroHeader(
                avatar: _avatar(),
                name: 'Haider Banna',
                userName: 'haide0014',
                bio: 'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة.',
                isVerified: true,
                rankLabel: 'BRONZE',
                stats: _stats,
                friendsCount: 254,
                onFriendsTap: () {},
                actions: _actions(),
                quickActions: [
                  ProfileGlassIconButton(
                    icon: Icons.mic_none_rounded,
                    onTap: () {},
                  ),
                  ProfileGlassIconButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    onTap: () {},
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Container(height: 2000, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    // Collapse the header: the identity must not trigger a layout assertion.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Stretch it back (overscroll) and settle again.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileHeroHeader survives a short viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ProfileHeroHeader(
                avatar: _avatar(),
                name: 'Haider Banna Al-Rashid Al-Kabir',
                userName: 'a_very_long_user_name_here',
                bio:
                    'نص طويل جداً لاختبار عدم تجاوز الحدود في الشاشات الصغيرة '
                    'حيث يكون ارتفاع الغلاف أكبر من الشاشة نفسها.',
                stats: _stats,
                friendsCount: 123456,
                onFriendsTap: () {},
                actions: _actions(),
              ),
              SliverToBoxAdapter(
                child: Container(height: 1200, color: Colors.black),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('DesktopBanner lays out its identity block', (tester) async {
    tester.view.physicalSize = const Size(780, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          body: DesktopBanner(
            avatar: _avatar(),
            name: 'Haider Banna',
            userName: 'haide0014',
            bio: 'هذا النص هو مثال لنص يمكن أن يستبدل في نفس المساحة.',
            rankLabel: 'BRONZE',
            stats: _stats,
            friendsCount: 254,
            onFriendsTap: () {},
            actions: _actions(),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Haider Banna'), findsOneWidget);
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/game_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../global_games/views/global_games_view.dart';
import '../../installed_games/views/installed_games_view.dart';

class ProfilePlayNowSection extends StatelessWidget {
  final List<dynamic> playNow;

  const ProfilePlayNowSection({super.key, required this.playNow});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDesktop = Platform.isWindows || Platform.isLinux;

    return CustomCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!isDesktop)
                Text(
                  'يلعب الآن',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              IconButton(
                onPressed: () => Get.to(() => GlobalGamesView()),
                tooltip: 'إضافة لعبة من المكتبة',
                icon: Icon(
                  Icons.add_circle_outline,
                  color: colorScheme.primary,
                ),
              ),
              TextButton(
                onPressed: () =>
                    Get.toNamed(AppRoutes.myGames, arguments: {'tab': 0}),
                child: const Text('عرض الكل'),
              ),
              if (isDesktop)
                IconButton(
                  onPressed: () => Get.to(() => InstalledGamesView()),
                  tooltip: 'استيراد الألعاب المثبتة على جهازك',
                  icon: Icon(
                    Icons.download_for_offline_outlined,
                    color: colorScheme.primary,
                  ),
                ),
            ],
          ),
          SizedBox(height: 10),
          _buildPlayNowContent(),
        ],
      ),
    );
  }

  Widget _buildPlayNowContent() {
    if (playNow.isEmpty) {
      return CustomCard(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Text(
          'لم تضف أي ألعاب بعد',
          style: TextStyle(
            color: Get.theme.colorScheme.onSurface.withOpacity(0.4),
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final games = playNow.map((item) {
      if (item is Map<String, dynamic>) {
        return Game.fromJson(item);
      }
      return Game(id: item.toString(), title: 'تحميل...');
    }).toList();

    return SizedBox(
      height: 180,
      child: HorizontalScrollbar(
        builder: (context, controller) => ListView.builder(
          controller: controller,
          scrollDirection: Axis.horizontal,
          itemCount: games.length,
          itemBuilder: (context, index) {
            final game = games[index];
            return Container(
              width: 130,
              margin: const EdgeInsetsDirectional.only(start: 14),
              child: GameCard(
                game: game,
                showTitle: true,
                showRating: false,
                onTap: game.id == null
                    ? null
                    : () => Get.toNamed(
                        AppRoutes.gameDetails,
                        arguments: {'gameId': game.id},
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';
import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

Widget buildVisitorPlayNowSection(BuildContext context, UserModel user) {
  return SizedBox(
    height: 180,
    child: HorizontalScrollbar(
      builder: (context, controller) => ListView.builder(
        controller: controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        clipBehavior: Clip.none,
        itemCount: user.playNow!.length,
        itemBuilder: (_, i) {
          final g = user.playNow![i] as Map<String, dynamic>;
          final img = (g['image'] ?? g['backgroundImage'] ?? '') as String;
          final t = (g['title'] ?? g['name'] ?? '') as String;
          final game = Game(
            id: g['id']?.toString(),
            title: t.isEmpty ? null : t,
            image: img.isEmpty ? null : img,
          );

          return Container(
            width: 130,
            margin: const EdgeInsetsDirectional.only(end: 14, bottom: 4),
            child: GameCard(
              game: game,
              showTitle: true,
              showRating: false,
              showMembershipBadges: false,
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

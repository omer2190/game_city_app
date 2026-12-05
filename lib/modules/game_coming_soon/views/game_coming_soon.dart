import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_dimensions.dart';
import 'package:game_city_app/shared/header.dart';
import 'package:game_city_app/shared/layout_mine.dart';
import 'package:game_city_app/shared/widgets/adaptive_grid_view.dart';
import 'package:game_city_app/shared/widgets/game_card.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../controllers/game_coming_soon_controller.dart';
import '../widgets/coming_soon_footer.dart';

class GameComingSoon extends StatefulWidget {
  const GameComingSoon({super.key});

  @override
  State<GameComingSoon> createState() => _GameComingSoonState();
}

class _GameComingSoonState extends State<GameComingSoon> {
  late final GameComingSoonController controller;

  // Whether this page created the controller. A pushed GameComingSoon route
  // registers its own controller via its binding and must not be closed here.
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<GameComingSoonController>();
    controller = Get.put(GameComingSoonController());
  }

  @override
  void dispose() {
    // Close the controller when the page is left so it stops working in the
    // background; it is re-created when the page is shown again.
    if (_ownsController) {
      Get.delete<GameComingSoonController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cols = AppDimensions.gameGridCrossAxisCount(context);
    // Narrower ratio for mobile (2 cols), wider for desktop (4-5 cols)
    final aspect = cols >= 4 ? 0.62 : 0.52;

    return LayoutMine(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Header(
            title: 'التقويم',
            trailing: IconButton(
              icon: const Icon(Icons.bookmark_rounded, color: Colors.amber),
              onPressed: () => Get.toNamed(AppRoutes.wishlist),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.fetchComingSoon(),
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.games.isEmpty) {
                  return const Center(
                    child: Text('لا توجد ألعاب قادمة حالياً'),
                  );
                }

                return AdaptiveGridView(
                  padding: const EdgeInsets.only(bottom: 20),
                  aspectRatio: aspect,
                  itemCount: controller.games.length,
                  gridColumns: cols,
                  itemBuilder: (context, index) {
                    final game = controller.games[index];
                    return GameCard(
                      game: game,
                      borderRadius: 16,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      showDealBadge: true,
                      showRating: false,
                      showWishlistButton: true,
                      showRemainingDays: true,
                      footer: ComingSoonFooter(game: game),
                      onTap: () => Get.toNamed(
                        AppRoutes.gameDetails,
                        arguments: {'gameId': game.id},
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

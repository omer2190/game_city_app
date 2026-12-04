import 'package:flutter/material.dart';
import 'package:game_city_app/shared/header.dart';
import 'package:game_city_app/shared/layout_mine.dart';
import 'package:get/get.dart';

import '../../../core/values/app_dimensions.dart';
import '../../../data/models/game_model.dart';
import '../../../shared/widgets/widgets.dart';
import '../../games/controllers/game_membership_controller.dart';
import '../controllers/global_games_controller.dart';

/// The full game catalogue, rendered with the shared [GameCard].
class GlobalGamesView extends StatelessWidget {
  GlobalGamesView({super.key});

  final GlobalGamesController controller = Get.put(GlobalGamesController());

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutMine(
      body: Column(
        children: [
          Header(title: 'جميع الألعاب', leading: BackButton()),
          CustomTextField(
            onChanged: (v) => controller.search(v),
            label: 'ابحث عن لعبة...',
            prefixIcon: Icons.search,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingWidget(message: 'جاري البحث...');
              }

              if (controller.games.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: colorScheme.onSurface.withOpacity(0.1),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لم نجد هذه اللعبة في مكتبتنا',
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.3),
                          fontSize: 16,
                        ),
                      ),
                      if (controller.searchQuery.value.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        CustomButton(
                          onPressed: () => controller.requestGameAddition(),
                          text: 'طلب إضافة اللعبة',
                          icon: const Icon(Icons.add_task),
                          type: ButtonType.outline,
                          width: 200,
                        ),
                      ],
                    ],
                  ),
                );
              }

              return NotificationListener<ScrollNotification>(
                onNotification: (ScrollNotification scrollInfo) {
                  if (!controller.isMoreLoading.value &&
                      controller.hasMore.value &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 100) {
                    controller.fetchGames(isLoadMore: true);
                  }
                  return false;
                },
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: AppDimensions.gameGridCrossAxisCount(
                      context,
                    ),
                    childAspectRatio: 0.63,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount:
                      controller.games.length +
                      (controller.hasMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.games.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Center(child: LoadingWidget()),
                      );
                    }

                    final item = controller.games[index];
                    if (item is! Map<String, dynamic>) {
                      return const SizedBox.shrink();
                    }

                    return _GlobalGameTile(game: Game.fromJson(item));
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// One catalogue poster with the wishlist and play-now toggles.
class _GlobalGameTile extends StatelessWidget {
  const _GlobalGameTile({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final membership = Get.isRegistered<GameMembershipController>()
        ? Get.find<GameMembershipController>()
        : null;

    return Obx(() {
      final isPlaying = membership?.stateOf(game.id).inPlayNow ?? false;

      return GameCard(
        game: game,
        showTitle: true,
        showDealBadge: true,
        showWishlistButton: true,
        actions: [
          GameCardActionButton(
            icon: isPlaying
                ? Icons.remove_circle_rounded
                : Icons.add_circle_rounded,
            color: isPlaying
                ? Colors.redAccent
                : Theme.of(context).colorScheme.primary,
            tooltip: isPlaying ? 'إزالة من العب الآن' : 'إضافة إلى العب الآن',
            onTap: () {
              if (membership == null) {
                Get.snackbar('تنبيه', 'يرجى تسجيل الدخول أولاً');
                return;
              }
              membership.togglePlayNow(game);
            },
          ),
        ],
      );
    });
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../data/models/game_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/error_widget.dart' as app_error;
import '../../../shared/widgets/game_card.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../controllers/games_list_controller.dart';

/// Dedicated paginated games page opened by the dashboard "عرض المزيد"
/// buttons (free giveaways, offers, suggested games).
class GamesListView extends StatefulWidget {
  const GamesListView({super.key});

  @override
  State<GamesListView> createState() => _GamesListViewState();
}

class _GamesListViewState extends State<GamesListView> {
  late final GamesListController controller;
  late final bool _ownsController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<GamesListController>();
    controller = Get.put(GamesListController());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (_ownsController) {
      Get.delete<GamesListController>();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      controller.loadMore();
    }
  }

  void _openGame(Game game) {
    if (game.id == null) return;
    Get.toNamed(AppRoutes.gameDetails, arguments: {'gameId': game.id});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutMine(
      body: Column(
        children: [
          Header(
            title: controller.title,
            leading: IconButton(
              tooltip: 'رجوع',
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: theme.colorScheme.onSurface,
              ),
              onPressed: () => Get.back(),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.games.isEmpty) {
                return const LoadingWidget(message: 'جاري تحميل الألعاب...');
              }

              if (controller.errorMessage.isNotEmpty &&
                  controller.games.isEmpty) {
                return app_error.ErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.reload,
                );
              }

              if (controller.games.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.sports_esports_outlined,
                        size: 64,
                        color: theme.colorScheme.onSurface.withOpacity(0.35),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد ألعاب متاحة حالياً',
                        style: TextStyle(
                          fontSize: 15,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final showLoader = controller.isLoadingMore.value;
              final width = MediaQuery.sizeOf(context).width;
              final columns = width >= AppBreakpoints.wideBreakpoint
                  ? 7
                  : width >= AppBreakpoints.tabletBreakpoint
                  ? 6
                  : width >= AppBreakpoints.mobileBreakpoint
                  ? 4
                  : 3;
              final spacing = width >= AppBreakpoints.mobileBreakpoint
                  ? 12.0
                  : 8.0;

              return RefreshIndicator(
                onRefresh: controller.reload,
                color: theme.colorScheme.primary,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    childAspectRatio: 0.63,
                    crossAxisSpacing: spacing,
                    mainAxisSpacing: spacing,
                  ),
                  itemCount: controller.games.length + (showLoader ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.games.length) {
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }
                    final game = controller.games[index];
                    return GameCard(
                      game: game,
                      onTap: () => _openGame(game),
                      showPrice: true,
                      showDealBadge: true,
                      showWishlistButton: true,
                    );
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

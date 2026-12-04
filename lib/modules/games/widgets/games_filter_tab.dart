import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../data/models/game_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/error_widget.dart' as app_error;
import '../../../shared/widgets/game_card.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../controllers/games_list_controller.dart';

/// One paginated tab inside the offers page.
///
/// Reuses [GamesListController] with a unique tag so every tab owns its own
/// list, pagination state and lifecycle. The tab stays alive after the first
/// build ([AutomaticKeepAliveClientMixin]) so swiping between tabs does not
/// refetch the list.
class GamesFilterTab extends StatefulWidget {
  const GamesFilterTab({
    super.key,
    required this.type,
    required this.title,
    required this.emptyMessage,
  });

  /// `/api/games/personalized` filter name
  /// (`giveaways`, `freeGames`, `discountedGames`).
  final String type;

  /// Title used by the controller (and its retry/error flows).
  final String title;

  /// Text shown when the filtered list is empty.
  final String emptyMessage;

  @override
  State<GamesFilterTab> createState() => _GamesFilterTabState();
}

class _GamesFilterTabState extends State<GamesFilterTab>
    with AutomaticKeepAliveClientMixin {
  late final String _tag = 'offers-${widget.type}';

  late final GamesListController controller;
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // A tag is required: the three tabs coexist and GetX keys controllers by
    // type, so untagged instances would collide.
    controller = Get.put(
      GamesListController(type: widget.type, title: widget.title),
      tag: _tag,
    );
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (Get.isRegistered<GamesListController>(tag: _tag)) {
      Get.delete<GamesListController>(tag: _tag);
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
    super.build(context);
    final theme = Theme.of(context);

    return Obx(() {
      if (controller.isLoading.value && controller.games.isEmpty) {
        return const LoadingWidget(message: 'جاري تحميل الألعاب...');
      }

      if (controller.errorMessage.isNotEmpty && controller.games.isEmpty) {
        return app_error.ErrorWidget(
          message: controller.errorMessage.value,
          onRetry: controller.reload,
        );
      }

      if (controller.games.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sports_esports_outlined,
                  size: 64,
                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.25),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.emptyMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant.withOpacity(0.75),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ],
            ),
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
      final spacing = width >= AppBreakpoints.mobileBreakpoint ? 12.0 : 8.0;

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
    });
  }
}

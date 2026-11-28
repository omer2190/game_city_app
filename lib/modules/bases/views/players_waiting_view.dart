import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../data/models/home_dashboard_model.dart';
import '../../../modules/community/views/user_profile_view.dart';
import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/error_widget.dart' as app_error;
import '../../../shared/widgets/loading_widget.dart';
import '../controllers/players_waiting_controller.dart';
import '../widgets/player_waiting_card.dart';

/// Dedicated page for players who share at least one `playNow` game with the
/// current user — opened from the dashboard "عرض المزيد".
class PlayersWaitingView extends StatefulWidget {
  const PlayersWaitingView({super.key});

  @override
  State<PlayersWaitingView> createState() => _PlayersWaitingViewState();
}

class _PlayersWaitingViewState extends State<PlayersWaitingView> {
  late final PlayersWaitingController controller;
  late final bool _ownsController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<PlayersWaitingController>();
    controller = Get.put(PlayersWaitingController());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (_ownsController) {
      Get.delete<PlayersWaitingController>();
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

  void _openPlayer(MatchmakerUser player) {
    final userId = player.user?.id;
    if (userId == null || userId.isEmpty) return;
    Get.to(() => UserProfileView(userId: userId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutMine(
      body: Column(
        children: [
          Header(
            title: 'لاعبون بانتظار انضمامك',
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
              if (controller.isLoading.value && controller.players.isEmpty) {
                return const LoadingWidget(message: 'جاري تحميل اللاعبين...');
              }

              if (controller.errorMessage.isNotEmpty &&
                  controller.players.isEmpty) {
                return app_error.ErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.reload,
                );
              }

              if (controller.players.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: 64,
                          color: theme.colorScheme.onSurface.withOpacity(0.35),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا يوجد لاعبون يشاركونك ألعابك حالياً.\nأضف ألعاباً إلى قائمة «ألعب الآن» ليظهر لك لاعبون.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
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
                  ? 4
                  : width >= AppBreakpoints.tabletBreakpoint
                  ? 3
                  : width >= AppBreakpoints.mobileBreakpoint
                  ? 2
                  : 1;

              return RefreshIndicator(
                onRefresh: controller.reload,
                color: theme.colorScheme.primary,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: 176,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: controller.players.length + (showLoader ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.players.length) {
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }
                    final player = controller.players[index];
                    return PlayerWaitingCard(
                      entry: player,
                      onTap: () => _openPlayer(player),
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

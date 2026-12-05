import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/widgets.dart';
import '../../games/controllers/game_membership_controller.dart';

/// The three per-user game lists in one place:
/// 0 — «قائمة الأمنيات» (the wishlist, bookmark)
/// 1 — «المفضلة»      (the liked games, heart)
/// 2 — «أكملتها»       (play-now + completed, check)
///
/// Open a specific tab with `Get.toNamed(AppRoutes.myGames, arguments: {'tab': n})`.
class MyGamesView extends StatefulWidget {
  const MyGamesView({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MyGamesView> createState() => _MyGamesViewState();
}

class _MyGamesViewState extends State<MyGamesView>
    with SingleTickerProviderStateMixin {
  static const _tabs = <({IconData icon, String label})>[
    (icon: Icons.bookmark_rounded, label: 'قائمة الأمنيات'),
    (icon: Icons.favorite_rounded, label: 'المفضلة'),
    (icon: Icons.check_circle_rounded, label: 'أكملتها'),
  ];

  late final TabController _tabController;

  GameMembershipController? get _membership =>
      Get.isRegistered<GameMembershipController>()
      ? Get.find<GameMembershipController>()
      : null;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, _tabs.length - 1),
    );

    Future.microtask(() {
      // Non-forced on purpose: the controller already dedupes concurrent loads,
      // so opening the screen never fires a second parallel refresh.
      _membership?.refreshAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Navigation ───────────────────────────────────────────────────────────

  void _openGame(Game game) {
    if (game.id == null) return;
    Get.toNamed(AppRoutes.gameDetails, arguments: {'gameId': game.id});
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return LayoutMine(
      body: Column(
        children: [
          Header(title: 'ألعابي', leading: BackButton()),
          Container(
            color: cs.secondary.withOpacity(0.35),
            child: TabBar(
              controller: _tabController,
              indicatorColor: cs.primary,
              labelColor: cs.primary,
              unselectedLabelColor: cs.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              tabs: _tabs
                  .map(
                    (tab) =>
                        Tab(icon: Icon(tab.icon, size: 18), text: tab.label),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWishlistTab(cs),
                _buildFavoritesTab(cs),
                _buildCompletedTab(cs),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 0: قائمة الأمنيات ────────────────────────────────────────────────

  Widget _buildWishlistTab(ColorScheme cs) {
    final membership = _membership;
    if (membership == null) {
      return _emptyState(cs, 'تعذر تحميل قائمة الأمنيات');
    }

    return Obx(() {
      if (membership.isLoading.value && membership.wishlistGames.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (membership.wishlistGames.isEmpty) {
        return _emptyState(
          cs,
          'لا توجد ألعاب في قائمة الأمنيات بعد.\nاضغط أيقونة الحفظ (المرجعية) على أي لعبة.',
        );
      }
      return RefreshIndicator(
        onRefresh: membership.refreshWishlist,
        color: cs.primary,
        child: _buildGrid(membership.wishlistGames),
      );
    });
  }

  // ── Tab 1: المفضلة ───────────────────────────────────────────────────────

  Widget _buildFavoritesTab(ColorScheme cs) {
    final membership = _membership;
    if (membership == null) {
      return _emptyState(cs, 'تعذر تحميل المفضلة');
    }

    return Obx(() {
      if (membership.isLoading.value && membership.likedGames.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (membership.likedGames.isEmpty) {
        return _emptyState(
          cs,
          'لا توجد ألعاب في المفضلة بعد.\nاضغط أيقونة القلب على أي لعبة.',
        );
      }
      return RefreshIndicator(
        onRefresh: membership.refreshLiked,
        color: cs.primary,
        child: _buildGrid(membership.likedGames),
      );
    });
  }

  // ── Tab 2: أكملتها ───────────────────────────────────────────────────────

  Widget _buildCompletedTab(ColorScheme cs) {
    final membership = _membership;
    if (membership == null) {
      return _emptyState(cs, 'تعذر تحميل قائمة أكملتها');
    }

    return Obx(() {
      if (membership.isLoading.value && membership.playNowGames.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (membership.playNowGames.isEmpty) {
        return _emptyState(
          cs,
          'لم تضف أي لعبة إلى أكملتها بعد.\nأضف ألعاباً من صفحة الألعاب أو من الألعاب المثبتة.',
        );
      }
      return RefreshIndicator(
        onRefresh: membership.refreshPlayNow,
        color: cs.primary,
        child: _buildGrid(membership.playNowGames),
      );
    });
  }

  // ── Shared widgets ───────────────────────────────────────────────────────

  Widget _buildGrid(List<Game> games) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 132).floor().clamp(2, 7);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.68,
          ),
          itemCount: games.length,
          itemBuilder: (context, index) {
            final game = games[index];
            return GameCard(
              game: game,
              onTap: () => _openGame(game),
              showPrice: true,
              showDealBadge: true,
            );
          },
        );
      },
    );
  }

  Widget _emptyState(ColorScheme cs, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sports_esports_outlined,
              size: 64,
              color: cs.onSurfaceVariant.withOpacity(0.25),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurfaceVariant.withOpacity(0.75),
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

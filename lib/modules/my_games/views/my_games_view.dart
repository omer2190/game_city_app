import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../data/repositories/games_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/widgets.dart';
import '../../games/controllers/game_membership_controller.dart';

/// The three game libraries in one place:
/// 0 — «العب الآن» (the user's library)
/// 1 — «المرجعية»  (the full catalogue)
/// 2 — «المفضلة»   (the wishlist)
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
  static const _tabs = ['العب الآن', 'المرجعية', 'المفضلة'];

  late final TabController _tabController;
  final GamesRepository _gamesRepository = GamesRepository();

  GameMembershipController? get _membership =>
      Get.isRegistered<GameMembershipController>()
      ? Get.find<GameMembershipController>()
      : null;

  // ── Catalogue (tab 1) state ──────────────────────────────────────────────
  final _catalog = <Game>[].obs;
  final _catalogLoading = false.obs;
  final _catalogLoadingMore = false.obs;
  final _catalogHasMore = true.obs;
  final _searchQuery = ''.obs;
  int _catalogPage = 1;
  Timer? _searchDebounce;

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
      _loadCatalog(reset: true);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  // ── Catalogue loading ────────────────────────────────────────────────────

  Future<void> _loadCatalog({bool reset = false}) async {
    if (reset) {
      if (_catalogLoading.value) return;
      _catalogLoading(true);
      _catalogPage = 1;
      _catalogHasMore(true);
      _catalog.clear();
    } else {
      if (_catalogLoading.value ||
          _catalogLoadingMore.value ||
          !_catalogHasMore.value) {
        return;
      }
      _catalogLoadingMore(true);
    }

    try {
      final items = await _gamesRepository.getGlobalGames(
        page: _catalogPage,
        search: _searchQuery.value,
      );

      final games = items
          .whereType<Map>()
          .map((e) => Game.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      _catalog.addAll(games);
      _catalogHasMore(games.length >= 20);
      _catalogPage++;

      // Merge the membership flags returned with the catalogue.
      _membership?.applyAll(games);
    } catch (_) {
      if (reset) _catalogHasMore(false);
    } finally {
      _catalogLoading(false);
      _catalogLoadingMore(false);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _searchQuery.value = value.trim();
      _loadCatalog(reset: true);
    });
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
              tabs: _tabs.map((label) => Tab(text: label)).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPlayNowTab(cs),
                _buildCatalogTab(cs),
                _buildWishlistTab(cs),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab 0: العب الآن ─────────────────────────────────────────────────────

  Widget _buildPlayNowTab(ColorScheme cs) {
    final membership = _membership;
    if (membership == null) {
      return _emptyState(cs, 'تعذر تحميل قائمة العب الآن');
    }

    return Obx(() {
      if (membership.isLoading.value && membership.playNowGames.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (membership.playNowGames.isEmpty) {
        return _emptyState(
          cs,
          'لم تضف أي لعبة بعد.\nأضف ألعاباً من تبويب «المرجعية».',
        );
      }
      return RefreshIndicator(
        onRefresh: membership.refreshPlayNow,
        color: cs.primary,
        child: _buildGrid(membership.playNowGames),
      );
    });
  }

  // ── Tab 1: المرجعية ──────────────────────────────────────────────────────

  Widget _buildCatalogTab(ColorScheme cs) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: CustomTextField(
            onChanged: _onSearchChanged,
            label: 'ابحث في كتالوج الألعاب...',
            prefixIcon: Icons.search,
          ),
        ),
        Expanded(
          child: Obx(() {
            if (_catalogLoading.value && _catalog.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_catalog.isEmpty) {
              return _emptyState(cs, 'لا توجد ألعاب مطابقة');
            }
            return NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                    notification.metrics.maxScrollExtent - 200) {
                  _loadCatalog();
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () => _loadCatalog(reset: true),
                color: cs.primary,
                child: _buildGrid(
                  _catalog,
                  trailing: _catalogLoadingMore.value
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ── Tab 2: المفضلة ───────────────────────────────────────────────────────

  Widget _buildWishlistTab(ColorScheme cs) {
    final membership = _membership;
    if (membership == null) {
      return _emptyState(cs, 'تعذر تحميل المفضلة');
    }

    return Obx(() {
      if (membership.isLoading.value && membership.wishlistGames.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (membership.wishlistGames.isEmpty) {
        return _emptyState(
          cs,
          'لا توجد ألعاب في المفضلة بعد.\nاضغط أيقونة الحفظ على أي لعبة.',
        );
      }
      return RefreshIndicator(
        onRefresh: membership.refreshWishlist,
        color: cs.primary,
        child: _buildGrid(membership.wishlistGames),
      );
    });
  }

  // ── Shared widgets ───────────────────────────────────────────────────────

  Widget _buildGrid(List<Game> games, {Widget? trailing}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 132).floor().clamp(2, 7);
        final itemCount = games.length + (trailing != null ? 1 : 0);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.68,
          ),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (index >= games.length) {
              return Center(child: trailing);
            }
            final game = games[index];
            return GameCard(
              game: game,
              onTap: () => _openGame(game),
              showPrice: true,
              showDealBadge: true,
              showWishlistButton: true,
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

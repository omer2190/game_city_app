import 'dart:async';
import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_breakpoints.dart';
import 'package:game_city_app/core/values/app_dimensions.dart';
import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/data/models/news_model.dart';
import 'package:game_city_app/modules/community/views/user_profile_view.dart';
import 'package:game_city_app/modules/home/controllers/home_controller.dart';
import 'package:game_city_app/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/error_widget.dart' as app_error;
import '../../../shared/widgets/widgets.dart';
import '../controllers/bases_controller.dart';
import '../../../data/models/home_dashboard_model.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../widgets/game_shelf.dart';
import '../widgets/players_waiting_section.dart';
import '../widgets/trending_news_section.dart';

class BasesPage extends StatefulWidget {
  const BasesPage({super.key});

  @override
  State<BasesPage> createState() => _BasesPageState();
}

class _BasesPageState extends State<BasesPage> {
  late final BasesController controller;

  // Whether this page created the controller. A pushed BasesPage shares the
  // controller of the shell tab and must not close it.
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<BasesController>();
    controller = Get.put(BasesController());
    // Poster cards render a wishlist toggle; make sure its controller exists
    // even when the wishlist tab has never been opened.
    if (!Get.isRegistered<WishlistController>()) {
      Get.put(WishlistController());
    }
  }

  @override
  void dispose() {
    // Close the controller when the page is left so it stops working in the
    // background; it is re-created when the page is shown again.
    if (_ownsController) {
      Get.delete<BasesController>();
    }
    super.dispose();
  }

  // ── Navigation ─────────────────────────────────────────────────────────

  void _openGame(Game game) {
    if (game.id == null) return;
    Get.toNamed(AppRoutes.gameDetails, arguments: {'gameId': game.id});
  }

  void _openGamesList({required String type, required String title}) {
    Get.toNamed(AppRoutes.gamesList, arguments: {'type': type, 'title': title});
  }

  void _openPlayersWaiting() {
    Get.toNamed(AppRoutes.playersWaiting);
  }

  void _openPlayerProfile(MatchmakerUser player) {
    final userId = player.user?.id;
    if (userId == null || userId.isEmpty) return;
    Get.to(() => UserProfileView(userId: userId));
  }

  /// "عرض المزيد" for news switches to the existing news tab instead of
  /// opening a duplicate page.
  void _openNewsTab() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changePage(2);
    } else {
      Get.toNamed(AppRoutes.news);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final sectionSpacing = AppDimensions.sectionSpacing(context);

    return LayoutMine(
      body: Obx(() {
        if (controller.isLoading.value && controller.dashboard.value == null) {
          return const Center(
            child: LoadingWidget(message: 'جاري تحميل الواجهة الرئيسية...'),
          );
        }

        final data = controller.dashboard.value;
        if (data == null) {
          return app_error.ErrorWidget(
            message: 'فشل تحميل البيانات',
            onRetry: () => controller.fetchDashboard(),
          );
        }

        final advertisements = data.advertisements ?? const <Advertisement>[];
        final trendingNews =
            data.trendingNews ?? data.latestNews ?? const <News>[];
        final freeGames = data.latestFreeGames ?? const <Game>[];
        final offers = data.discountedGames ?? const <Game>[];
        final playersWaiting =
            data.playersWaiting ??
            data.randomMatchmakers ??
            const <MatchmakerUser>[];
        final suggested = data.suggestedGames ?? const <Game>[];

        return RefreshIndicator(
          onRefresh: () => controller.fetchDashboard(),
          color: colorScheme.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Advertisements carousel ────────────────────────────
              if (advertisements.isNotEmpty)
                SliverToBoxAdapter(
                  child: AdsCarouselWidget(ads: advertisements),
                ),

              // ── Trending news (1 hero + 2 compact) ────────────────
              if (trendingNews.isNotEmpty)
                SliverToBoxAdapter(
                  child: TrendingNewsSection(
                    news: trendingNews,
                    onSeeMore: _openNewsTab,
                  ),
                ),

              // ── Free games right now ───────────────────────────────
              if (freeGames.isNotEmpty)
                SliverToBoxAdapter(
                  child: GameShelf(
                    title: 'ألعاب حالياً مجانية',
                    games: freeGames,
                    onGameTap: _openGame,
                    onSeeMore: () => _openGamesList(
                      type: 'giveaways',
                      title: 'ألعاب مجانية الآن',
                    ),
                  ),
                ),

              // ── Offers available right now ─────────────────────────
              if (offers.isNotEmpty)
                SliverToBoxAdapter(
                  child: GameShelf(
                    title: 'عروض حالياً متوفرة',
                    games: offers,
                    onGameTap: _openGame,
                    onSeeMore: () => _openGamesList(
                      type: 'discountedGames',
                      title: 'عروض متاحة الآن',
                    ),
                  ),
                ),

              // ── Players waiting for you ────────────────────────────
              if (playersWaiting.isNotEmpty)
                SliverToBoxAdapter(
                  child: PlayersWaitingSection(
                    players: playersWaiting,
                    onSeeMore: _openPlayersWaiting,
                    onPlayerTap: _openPlayerProfile,
                  ),
                ),

              // ── Suggested for you ──────────────────────────────────
              if (suggested.isNotEmpty)
                SliverToBoxAdapter(
                  child: GameShelf(
                    title: 'ألعاب مقترحة لك',
                    games: suggested,
                    onGameTap: _openGame,
                    onSeeMore: () => _openGamesList(
                      type: 'forYou',
                      title: 'ألعاب مقترحة لك',
                    ),
                  ),
                ),

              // ── Bottom breathing room ──────────────────────────────
              SliverToBoxAdapter(child: SizedBox(height: sectionSpacing + 100)),
            ],
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Ads Carousel Widget – auto-slide, desktop-compatible, no image crop/distort
// ═══════════════════════════════════════════════════════════════════════════════

class AdsCarouselWidget extends StatefulWidget {
  final List<Advertisement> ads;

  const AdsCarouselWidget({super.key, required this.ads});

  @override
  State<AdsCarouselWidget> createState() => _AdsCarouselWidgetState();
}

class _AdsCarouselWidgetState extends State<AdsCarouselWidget> {
  late PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _isUserInteracting) return;

      final total = widget.ads.length;
      if (total == 0) return;

      final nextPage = (_currentPage + 1) % total;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _onUserInteraction() {
    _isUserInteracting = true;
    _autoSlideTimer?.cancel();
    // Resume auto-slide after 6 seconds of no interaction
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        _isUserInteracting = false;
        _startAutoSlide();
      }
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > AppBreakpoints.mobileBreakpoint;

    // Responsive sizing
    final carouselHeight = isDesktop ? 340.0 : 200.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ─── Carousel ────────────────────────────────────────────────
        SizedBox(
          height: carouselHeight,
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) {
              _onUserInteraction();
              return false;
            },
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: carouselHeight,
                  maxWidth: 700,
                ),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.ads.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final ad = widget.ads[index];
                    return _AdCard(ad: ad);
                  },
                ),
              ),
            ),
          ),
        ),

        // ─── Dot Indicators ─────────────────────────────────────────
        if (widget.ads.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.ads.length, (index) {
                final isActive = _currentPage == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: isActive ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: isActive
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white24,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

// ─── Single Ad Card ─────────────────────────────────────────────────────────

class _AdCard extends StatelessWidget {
  final Advertisement ad;
  const _AdCard({required this.ad});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: (ad.imageUrl != null && ad.imageUrl!.isNotEmpty)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: ad.imageUrl!,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => const Center(
                  child: Icon(
                    Icons.campaign_outlined,
                    color: Colors.white24,
                    size: 56,
                  ),
                ),
              ),
            )
          : const Center(
              child: Icon(
                Icons.campaign_outlined,
                color: Colors.white24,
                size: 56,
              ),
            ),
    );
  }
}

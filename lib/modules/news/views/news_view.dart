import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_breakpoints.dart';
import 'package:game_city_app/core/values/app_dimensions.dart';
import 'package:game_city_app/routes/app_routes.dart';
import 'package:game_city_app/shared/layout_mine.dart';
import 'package:get/get.dart';
import '../../../data/models/news_model.dart';
import '../controllers/news_controller.dart';
import '../widgets/news_header.dart';
import '../widgets/news_card.dart';
import '../../../shared/widgets/widgets.dart';

class NewsView extends StatefulWidget {
  const NewsView({super.key});

  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView>
    with SingleTickerProviderStateMixin {
  late final NewsController controller;
  final TextEditingController searchController = TextEditingController();

  // Whether this page created the controller. A pushed NewsView route shares
  // the controller of the shell tab and must not close it.
  late final bool _ownsController;

  /// Drives the collapse / expand animation of the top bar
  /// (search + sort + tabs + categories).
  late final AnimationController _topBarController;

  /// Drives the swipeable content pages (استكشاف / الأخبار / ألعاب قادمة).
  late final PageController _pageController;

  /// Slides the pages when a tab is selected from the header.
  late final Worker _tabSyncWorker;

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<NewsController>();
    controller = Get.put(NewsController());
    _topBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1,
    );
    _pageController = PageController(initialPage: controller.selectedTab.value);

    // Tapping a tab in the header slides to the selected page.
    _tabSyncWorker = ever<int>(controller.selectedTab, (index) {
      // Bring the bar back: after scrolling a page down it is collapsed, and
      // switching tabs does not emit a scroll notification on the new page,
      // so it would stay hidden and the tabs would be unreachable.
      _setTopBarVisible(true);

      if (_pageController.hasClients &&
          _pageController.page?.round() != index) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _tabSyncWorker.dispose();
    _pageController.dispose();
    _topBarController.dispose();
    searchController.dispose();
    // Close the controller when the page is left so it stops working in the
    // background; it is re-created when the page is shown again.
    if (_ownsController) {
      Get.delete<NewsController>();
    }
    super.dispose();
  }

  // ── Top bar visibility ──────────────────────────────────────────────

  void _setTopBarVisible(bool visible) {
    final status = _topBarController.status;
    if (visible) {
      if (status != AnimationStatus.forward &&
          status != AnimationStatus.completed) {
        _topBarController.forward();
      }
    } else {
      if (status != AnimationStatus.reverse &&
          status != AnimationStatus.dismissed) {
        _topBarController.reverse();
      }
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    // Ignore horizontal scrolls (swiping between the tabs).
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is! ScrollUpdateNotification &&
        notification is! OverscrollNotification) {
      return false;
    }

    final metrics = notification.metrics;

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;

      // Hide the bar while scrolling down, reveal it while scrolling up.
      if (delta > 0 && metrics.pixels > 60) {
        _setTopBarVisible(false);
      } else if (delta < 0) {
        _setTopBarVisible(true);
      }
    }

    // Always reveal the bar when back at the very top.
    if (metrics.pixels <= 5) {
      _setTopBarVisible(true);
    }

    // Infinite scroll pagination for the visible tab only.
    if (metrics.pixels >= metrics.maxScrollExtent - 200) {
      controller.loadMoreActiveTab();
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutMine(
      body: RefreshIndicator(
        onRefresh: () async => controller.fetchNews(),
        // The page lists live inside the PageView, one viewport below this
        // indicator, so the default predicate (depth == 0) would only ever
        // see the horizontal pager and pull-to-refresh would never fire.
        notificationPredicate: (notification) =>
            notification.depth == 1 &&
            notification.metrics.axis == Axis.vertical,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: Column(
            children: [
              // ── Collapsible top bar ─────────────────────────────────
              AnimatedBuilder(
                animation: _topBarController,
                builder: (context, child) => ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: _topBarController.value,
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NewsHeader(
                      controller: controller,
                      searchController: searchController,
                    ),
                    // NewsCategories(controller: controller),
                  ],
                ),
              ),

              // ── Content: swipeable pages ──────────────────────────
              Expanded(
                // The PageView must stay mounted at all times. Swapping it
                // for a loading widget detaches [_pageController], and the
                // new PageView built afterwards starts again at its
                // `initialPage` — so the header would highlight «الأخبار»
                // while the body showed «استكشاف». Every page renders its
                // own loading state instead.
                child: Obx(() {
                  // Mouse drag is enabled so desktop users can swipe too.
                  return ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: const {
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.trackpad,
                        PointerDeviceKind.stylus,
                      },
                    ),
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: controller.selectTab,
                      children: [
                        _buildExplorePage(context),
                        _buildForYouPage(context),
                        _buildUpcomingPage(context),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Feed pages ──────────────────────────────────────────────────────

  /// Tab 1 — news about the games the user follows.
  Widget _buildForYouPage(BuildContext context) {
    final items = controller.sortedItems(controller.forYou);
    final loadingMore = controller.forYou.isLoadingMore.value;

    // First load: show the spinner inside the page (not instead of the
    // PageView) so the pager keeps its position and stays in sync with the
    // selected tab.
    if (items.isEmpty &&
        controller.forYou.isLoading.value &&
        !controller.forYou.isLoaded.value) {
      return const LoadingWidget(message: 'جاري تحميل الأخبار...');
    }

    if (items.isEmpty) {
      return _buildForYouEmpty(context);
    }

    final list = context.isDesktop
        ? _buildNewsGrid(context, items, loadingMore, showMatch: true)
        : _buildNewsList(context, items, loadingMore, showMatch: true);

    return Column(
      children: [
        if (controller.needsMoreGames) _buildPersonalizeBanner(context),
        Expanded(child: list),
      ],
    );
  }

  /// Tab 0 (default) — everything that is not in the personalized feed.
  Widget _buildExplorePage(BuildContext context) {
    final items = controller.sortedItems(controller.explore);
    final loadingMore = controller.explore.isLoadingMore.value;

    if (items.isEmpty) {
      if (controller.explore.isLoading.value) {
        return const LoadingWidget(message: 'جاري تحميل الأخبار...');
      }
      return _buildExploreEmpty(context);
    }

    return _buildNewsList(context, items, loadingMore);
  }

  // ── Upcoming games page ─────────────────────────────────────────────

  /// Tab 2 — games that are not released yet (nearest release first).
  Widget _buildUpcomingPage(BuildContext context) {
    final upcoming = controller.upcoming;
    final items = upcoming.items.toList();

    if (!upcoming.isLoaded.value) {
      return const LoadingWidget(message: 'جاري تحميل الألعاب القادمة...');
    }

    if (items.isEmpty) {
      return _buildUpcomingEmpty(context);
    }

    final loadingMore = upcoming.isLoadingMore.value;

    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = AppDimensions.cardSpacing(context);
        final padding = EdgeInsets.fromLTRB(
          AppDimensions.horizontalPadding(context),
          8,
          AppDimensions.horizontalPadding(context),
          24,
        );

        // Wrap keeps every poster at the same size: the cards do not stretch
        // with the window like a GridView cell would.
        // 3 cards per row on phones, growing with the screen.
        final width = constraints.maxWidth;
        final columns = width >= AppBreakpoints.wideBreakpoint
            ? 6
            : width >= AppBreakpoints.tabletBreakpoint
            ? 5
            : width >= AppBreakpoints.mobileBreakpoint
            ? 4
            : 3;
        final available = constraints.maxWidth - padding.horizontal;
        final cardWidth = ((available - spacing * (columns - 1)) / columns)
            .clamp(80.0, 190.0)
            .toDouble();
        const cardAspect = 0.62; // poster width / height
        final cardHeight = cardWidth / cardAspect;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final game in items)
                SizedBox(
                  width: cardWidth,
                  height: cardHeight,
                  child: GameCard(
                    game: game,
                    borderRadius: 16,
                    showDealBadge: true,
                    showRemainingDays: true,
                    onTap: () => Get.toNamed(
                      AppRoutes.gameDetails,
                      arguments: {'gameId': game.id},
                    ),
                  ),
                ),
              if (loadingMore)
                SizedBox(
                  width: cardWidth,
                  height: cardHeight,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ── News list (mobile / tablet) ─────────────────────────────────────

  Widget _buildNewsList(
    BuildContext context,
    List<News> items,
    bool showLoader, {
    bool showMatch = false,
  }) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length + (showLoader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < items.length) {
          return NewsCard(news: items[index], showMatch: showMatch);
        }
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }

  // ── News grid (desktop) ─────────────────────────────────────────────

  Widget _buildNewsGrid(
    BuildContext context,
    List<News> items,
    bool showLoader, {
    bool showMatch = false,
  }) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final news in items)
            Container(
              constraints: const BoxConstraints(maxWidth: 400, minHeight: 350),
              child: NewsCard(news: news, showMatch: showMatch),
            ),
          if (showLoader)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
        ],
      ),
    );
  }

  // ── Empty states ────────────────────────────────────────────────────

  Widget _buildForYouEmpty(BuildContext context) {
    return _emptyState(
      context,
      icon: Icons.auto_awesome_outlined,
      title: 'لا توجد أخبار عن ألعابك بعد',
      subtitle:
          'أضف ألعاباً إلى «قائمة الأمنيات» أو «المفضلة» أو «أكملتها» وسنعرض لك أخبارها هنا تلقائياً.',
      actionLabel: 'تصفح الاستكشاف',
      onAction: () => controller.selectTab(NewsController.exploreTabIndex),
    );
  }

  Widget _buildExploreEmpty(BuildContext context) {
    return _emptyState(
      context,
      icon: Icons.explore_off_outlined,
      title: 'لا توجد أخبار أخرى',
      subtitle: 'لقد اطّلعت على كل الأخبار المتاحة حالياً. عد لاحقاً للمزيد.',
    );
  }

  Widget _buildUpcomingEmpty(BuildContext context) {
    final search = controller.searchText.value.trim();

    return _emptyState(
      context,
      icon: Icons.event_busy_rounded,
      title: search.isEmpty
          ? 'لا توجد ألعاب قادمة حالياً'
          : 'لا توجد نتائج لـ «$search»',
      subtitle: search.isEmpty
          ? 'لم يُعلن عن ألعاب جديدة بعد. تحقق مرة أخرى قريباً.'
          : 'جرّب اسماً آخر أو امسح البحث لعرض كل الألعاب القادمة.',
      actionLabel: search.isEmpty ? null : 'مسح البحث',
      onAction: search.isEmpty
          ? null
          : () {
              searchController.clear();
              controller.setSearch('');
            },
    );
  }

  Widget _emptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 64,
              color: cs.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: cs.onSurface,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: Text(actionLabel),
                style: OutlinedButton.styleFrom(
                  foregroundColor: cs.primary,
                  side: BorderSide(color: cs.primary.withValues(alpha: 0.5)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── "Personalize your feed" banner ──────────────────────────────────

  Widget _buildPersonalizeBanner(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.tune_rounded, size: 18, color: cs.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'أضف ألعاباً إلى مكتبتك لتصبح الأخبار مخصصة لك',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Get.toNamed(
              AppRoutes.gamesList,
              arguments: {'type': 'library', 'title': 'المكتبة'},
            ),
            child: const Text('أضف الآن'),
          ),
        ],
      ),
    );
  }
}

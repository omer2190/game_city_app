import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_breakpoints.dart';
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

  /// Drives the swipeable content pages (استكشاف / الأخبار).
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

              // ── Content: swipeable pages (استكشاف / الأخبار) ────────
              Expanded(
                child: Obx(() {
                  final active =
                      controller.selectedTab.value ==
                          NewsController.forYouTabIndex
                      ? controller.forYou
                      : controller.explore;

                  // First load of the visible tab only.
                  if (active.isLoading.value &&
                      !active.isLoaded.value &&
                      active.isEmpty) {
                    return const LoadingWidget(
                      message: 'جاري تحميل الأخبار...',
                    );
                  }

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
        return const Center(child: CircularProgressIndicator());
      }
      return _buildExploreEmpty(context);
    }

    return _buildNewsList(context, items, loadingMore);
  }

  // ── News list (mobile / tablet) ─────────────────────────────────────

  Widget _buildNewsList(
    BuildContext context,
    List<News> items,
    bool showLoader, {
    bool showMatch = false,
  }) {
    return ListView.builder(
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

  // ── Explore grid (responsive, all sizes) ────────────────────────────

  Widget _buildExploreGrid(
    BuildContext context,
    List<News> items,
    bool showLoader,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1100
            ? 5
            : width >= 850
            ? 4
            : width >= 600
            ? 3
            : 2;

        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 16 / 9,
          ),
          itemCount: items.length + (showLoader ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < items.length) {
              return NewsCard(news: items[index]);
            }
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
        );
      },
    );
  }

  // ── Empty states ────────────────────────────────────────────────────

  Widget _buildForYouEmpty(BuildContext context) {
    return _emptyState(
      context,
      icon: Icons.auto_awesome_outlined,
      title: 'لا توجد أخبار عن ألعابك بعد',
      subtitle:
          'أضف ألعاباً إلى «العب الآن» أو «المفضلة» وسنعرض لك أخبارها هنا تلقائياً.',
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
            onPressed: () =>
                Get.toNamed(AppRoutes.myGames, arguments: {'tab': 1}),
            child: const Text('أضف الآن'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/news_model.dart';
import '../../../data/repositories/games_repository.dart';
import '../../../data/repositories/news_repository.dart';

/// Independent pagination state for one feed tab.
///
/// The news tabs («الأخبار» and «استكشاف») must never share a page counter or a
/// loading flag, otherwise scrolling one tab breaks the other.
class NewsFeedState {
  NewsFeedState({required this.feed});

  /// `forYou` or `explore`.
  final String feed;

  final items = <News>[].obs;
  final page = 0.obs;
  final total = 0.obs;
  final hasMore = true.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isLoaded = false.obs;
  final isPersonalized = false.obs;

  /// Guards against duplicates across pages (the backend may overlap briefly
  /// while new articles are published).
  final seenIds = <String>{};

  bool get isEmpty => items.isEmpty;

  void reset() {
    items.clear();
    seenIds.clear();
    page.value = 0;
    total.value = 0;
    hasMore.value = true;
    isLoaded.value = false;
  }

  /// Appends only articles that were not added before; returns added count.
  int append(Iterable<News> incoming) {
    var added = 0;
    for (final news in incoming) {
      final id = news.id;
      if (id != null && id.isNotEmpty && !seenIds.add(id)) continue;
      items.add(news);
      added++;
    }
    return added;
  }
}

/// Pagination state of the «ألعاب قادمة» tab.
///
/// Games come from the games endpoint (not the news feed), so they need their
/// own page counter, loading flags and duplicate guard.
class UpcomingGamesState {
  final items = <Game>[].obs;
  final page = 0.obs;
  final total = 0.obs;
  final hasMore = true.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isLoaded = false.obs;

  /// Guards against duplicates across pages.
  final seenIds = <String>{};

  bool get isEmpty => items.isEmpty;

  void reset() {
    items.clear();
    seenIds.clear();
    page.value = 0;
    total.value = 0;
    hasMore.value = true;
    isLoaded.value = false;
  }

  /// Appends only games that were not added before; returns added count.
  int append(Iterable<Game> incoming) {
    var added = 0;
    for (final game in incoming) {
      final id = game.id;
      if (id != null && id.isNotEmpty && !seenIds.add(id)) continue;
      items.add(game);
      added++;
    }
    return added;
  }
}

class NewsController extends GetxController {
  final NewsRepository _newsRepository = NewsRepository();
  final GamesRepository _gamesRepository = GamesRepository();

  static const int _pageSize = 20;
  static const int _upcomingPageSize = 20;

  /// Articles about the games the user follows.
  final forYou = NewsFeedState(feed: 'forYou');

  /// Everything else (never repeats [forYou]).
  final explore = NewsFeedState(feed: 'explore');

  /// Games that are not released yet, nearest release first.
  final upcoming = UpcomingGamesState();

  var newsTypes = <NewsType>[].obs;

  // Filtering and searching (shared by both feeds)
  var selectedTypeId = ''.obs;
  var searchText = ''.obs;
  var sortBy = 'الأحدث'.obs; // 'الأحدث' or 'الأقدم'

  /// Tab indexes — must match the header order and the PageView children:
  /// 0 = استكشاف, 1 = الأخبار, 2 = ألعاب قادمة.
  static const int exploreTabIndex = 0;
  static const int forYouTabIndex = 1;
  static const int upcomingTabIndex = 2;

  /// Currently selected top tab.
  ///
  /// «استكشاف» is the default screen because it works for every visitor,
  /// including signed-out users with no games in their library.
  var selectedTab = exploreTabIndex.obs;

  @override
  void onInit() {
    super.onInit();
    fetchExplore();
  }

  // ── Derived state ────────────────────────────────────────────────────────

  /// Pagination state of the visible **news** tab.
  ///
  /// «ألعاب قادمة» keeps its own state in [upcoming], so the tab-aware
  /// helpers ([refreshActiveTab], [loadMoreActiveTab]) branch before using it.
  NewsFeedState get activeFeed =>
      selectedTab.value == forYouTabIndex ? forYou : explore;

  /// Whether the backend could personalize «الأخبار» from the user's games.
  bool get isPersonalized => forYou.isPersonalized.value;

  /// True when we fell back to the latest news because the library is empty.
  bool get needsMoreGames =>
      forYou.isLoaded.value && !forYou.isPersonalized.value;

  /// Kept for backward compatibility with older call sites.
  bool get isLoading => activeFeed.isLoading.value;
  bool get isMoreLoading => activeFeed.isLoadingMore.value;

  /// Sorted copy of a feed's items (respects the sort menu).
  List<News> sortedItems(NewsFeedState state) {
    final list = state.items.toList();
    if (sortBy.value == 'الأحدث') {
      list.sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
    } else {
      list.sort(
        (a, b) =>
            (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)),
      );
    }
    return list;
  }

  /// Items of the tab currently visible (used by older widgets).
  List<News> get filteredNews => sortedItems(activeFeed);

  // ── Tab handling ─────────────────────────────────────────────────────────

  /// Selects the top tab (0 = استكشاف, 1 = الأخبار, 2 = ألعاب قادمة).
  ///
  /// «استكشاف» loads immediately; the other tabs load lazily the first time
  /// they are opened, so the default screen needs a single request.
  void selectTab(int index) {
    if (index < exploreTabIndex || index > upcomingTabIndex) return;
    if (selectedTab.value == index) return;
    selectedTab.value = index;

    if (index == forYouTabIndex &&
        !forYou.isLoaded.value &&
        !forYou.isLoading.value) {
      fetchForYou();
    }

    if (index == exploreTabIndex &&
        !explore.isLoaded.value &&
        !explore.isLoading.value) {
      fetchExplore();
    }

    if (index == upcomingTabIndex) {
      ensureUpcoming();
    }
  }

  // ── Fetching ─────────────────────────────────────────────────────────────

  Future<void> fetchForYou() => _fetch(forYou, reset: true);

  Future<void> fetchExplore() => _fetch(explore, reset: true);

  /// Pull-to-refresh: reloads only the visible tab.
  Future<void> refreshActiveTab() {
    if (selectedTab.value == upcomingTabIndex) return fetchUpcoming();
    return _fetch(activeFeed, reset: true);
  }

  /// Kept for backward compatibility.
  Future<void> fetchNews() => refreshActiveTab();

  /// Infinite scroll: loads the next page of the visible tab only.
  Future<void> loadMoreActiveTab() {
    if (selectedTab.value == upcomingTabIndex) {
      return _fetchUpcoming(reset: false);
    }
    return _fetch(activeFeed, reset: false);
  }

  /// Kept for backward compatibility.
  Future<void> loadMoreNews() => loadMoreActiveTab();

  Future<void> _fetch(NewsFeedState state, {required bool reset}) async {
    if (reset) {
      if (state.isLoading.value) return;
      state.reset();
      state.isLoading.value = true;
    } else {
      if (state.isLoading.value ||
          state.isLoadingMore.value ||
          !state.hasMore.value) {
        return;
      }
      state.isLoadingMore.value = true;
    }

    final nextPage = reset ? 1 : state.page.value + 1;

    try {
      final response = await _newsRepository.getNewsFeed(
        feed: state.feed,
        page: nextPage,
        limit: _pageSize,
        newsType: selectedTypeId.value,
        search: searchText.value,
      );

      state.append(response.news ?? const <News>[]);
      state.page.value = nextPage;
      state.total.value = response.total ?? state.items.length;
      state.isLoaded.value = true;
      state.isPersonalized.value = response.personalized;

      final totalPages = response.totalPages ?? 0;
      final received = response.news?.length ?? 0;
      state.hasMore.value = totalPages > 0
          ? nextPage < totalPages
          : received >= _pageSize;

      final types = response.newsTypes;
      if (types != null && types.isNotEmpty) {
        newsTypes.assignAll(types);
      }
    } catch (e) {
      debugPrint('News feed (${state.feed}) error: $e');
      if (reset && Get.context != null) {
        Get.snackbar('خطأ', 'تعذر تحميل الأخبار');
      }
    } finally {
      state.isLoading.value = false;
      state.isLoadingMore.value = false;
    }
  }

  // ── Upcoming games ───────────────────────────────────────────────────────

  /// Loads the first page of upcoming games (nearest release first).
  Future<void> fetchUpcoming() => _fetchUpcoming(reset: true);

  /// Loads the tab the first time it is opened (no-op once loaded/loading).
  void ensureUpcoming() {
    if (upcoming.isLoaded.value || upcoming.isLoading.value) return;
    fetchUpcoming();
  }

  Future<void> _fetchUpcoming({required bool reset}) async {
    final state = upcoming;

    if (reset) {
      if (state.isLoading.value) return;
      state.reset();
      state.isLoading.value = true;
    } else {
      if (state.isLoading.value ||
          state.isLoadingMore.value ||
          !state.hasMore.value ||
          !state.isLoaded.value) {
        return;
      }
      state.isLoadingMore.value = true;
    }

    final nextPage = reset ? 1 : state.page.value + 1;

    try {
      final response = await _gamesRepository.getGames(
        type: 'coming_soon',
        page: nextPage,
        limit: _upcomingPageSize,
        search: searchText.value,
      );

      final games = _parseGames(response['items']);
      state.append(games);
      state.page.value = nextPage;
      state.isLoaded.value = true;

      // `/api/games` returns `total` but not `totalPages`.
      final total = (response['total'] as num?)?.toInt();
      if (total != null) state.total.value = total;

      final totalPages = total != null && total > 0
          ? (total / _upcomingPageSize).ceil()
          : 0;
      state.hasMore.value = totalPages > 0
          ? nextPage < totalPages
          : games.length >= _upcomingPageSize;
    } catch (e) {
      debugPrint('Upcoming games error: $e');
      if (reset) {
        // Stop the spinner so the empty state can offer pull-to-refresh.
        state.isLoaded.value = true;
        if (Get.context != null) {
          Get.snackbar('خطأ', 'تعذر تحميل الألعاب القادمة');
        }
      }
    } finally {
      state.isLoading.value = false;
      state.isLoadingMore.value = false;
    }
  }

  List<Game> _parseGames(dynamic rawItems) {
    if (rawItems is! List) return const <Game>[];
    return [
      for (final raw in rawItems)
        if (raw is Map<String, dynamic>)
          Game.fromJson(raw)
        else if (raw is Map)
          Game.fromJson(Map<String, dynamic>.from(raw)),
    ];
  }

  // ── Filters ──────────────────────────────────────────────────────────────

  void setCategory(String typeId) {
    if (selectedTypeId.value == typeId) return;
    selectedTypeId.value = typeId;
    _invalidateFeeds();
  }

  void setSearch(String text) {
    final trimmed = text.trim();
    if (searchText.value == trimmed) return;
    searchText.value = trimmed;
    _invalidateFeeds();
  }

  void setSort(String sort) {
    sortBy.value = sort;
  }

  /// The other tabs become stale, so they reload the next time they are opened.
  void _invalidateFeeds() {
    forYou.reset();
    explore.reset();
    upcoming.reset();

    if (selectedTab.value == upcomingTabIndex) {
      _fetchUpcoming(reset: true);
      return;
    }

    _fetch(selectedTab.value == forYouTabIndex ? forYou : explore, reset: true);
  }
}

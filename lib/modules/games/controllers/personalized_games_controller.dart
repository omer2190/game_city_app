import 'package:get/get.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/game_section_model.dart';
import '../../../data/repositories/games_repository.dart';

class PersonalizedGamesController extends GetxController {
  final GamesRepository _repository = GamesRepository();

  // ── Sections state ──────────────────────────────────────────────────────
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  /// القوائم الديناميكية القادمة من الباك إند (عنوان + محتوى + ترتيب).
  final sections = <GameSection>[].obs;

  // ── Search mode flag ────────────────────────────────────────────────────
  final isSearchMode = false.obs;

  // ── Search / Filter / Pagination state ──────────────────────────────────
  final searchResults = <Game>[].obs;
  final searchLoading = false.obs;
  final isLoadingMore = false.obs;
  final searchError = ''.obs;

  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final totalCount = 0.obs;
  final hasMore = true.obs;

  final searchQuery = ''.obs;
  final selectedType = ''.obs;
  final selectedGenre = ''.obs;
  final sectionTitle = ''.obs;

  // Available filters (from /api/games/filters)
  final genres = <String>[].obs;
  final sourceTypes = <String>[].obs;
  final platforms = <String>[].obs;
  final filtersLoading = false.obs;

  // ── Lifecycle ───────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    fetchPersonalizedGames();
    _fetchFilters();
  }

  // ── Sections fetching ───────────────────────────────────────────────────

  Future<void> fetchPersonalizedGames() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _repository.getPersonalizedGames();

      if (response['success'] == true) {
        sections.value = _parseSections(response);
      } else {
        errorMessage.value = 'حدث خطأ في تحميل البيانات';
      }
    } catch (e) {
      errorMessage.value = 'تعذر الاتصال بالخادم';
    } finally {
      isLoading.value = false;
    }
  }

  /// يقرأ القوائم الديناميكية، ويرجع للقوائم القديمة عند غيابها.
  List<GameSection> _parseSections(Map<String, dynamic> response) {
    final rawSections = response['sections'];

    if (rawSections is List && rawSections.isNotEmpty) {
      final parsed =
          rawSections
              .whereType<Map>()
              .map(
                (item) => GameSection.fromJson(Map<String, dynamic>.from(item)),
              )
              .where((section) => section.title.isNotEmpty)
              .toList()
            ..sort((a, b) => a.order.compareTo(b.order));
      return parsed;
    }

    return _legacySections(response);
  }

  /// توافق مع باك إند قديم لا يرسل `sections`.
  List<GameSection> _legacySections(Map<String, dynamic> response) {
    const legacy = [
      {'key': 'giveaways', 'title': 'مجانية الآن'},
      {'key': 'discountedGames', 'title': 'عليها تخفيض'},
      {'key': 'freeGames', 'title': 'مجانية دائما'},
      {'key': 'recentlyAdded', 'title': 'صدرت حديثا'},
      {'key': 'topRated', 'title': 'الأعلى تقييماً'},
      {'key': 'mostPlayed', 'title': 'الأكثر لعباً'},
      {'key': 'forYou', 'title': 'ألعاب لك'},
    ];

    final result = <GameSection>[];
    for (final entry in legacy) {
      final games = _parseGames(response[entry['key']]);
      if (games.isEmpty) continue;
      result.add(
        GameSection(
          id: '',
          title: entry['title']!,
          kind: 'preset',
          presetKey: entry['key'],
          games: games,
        ),
      );
    }
    return result;
  }

  List<Game> _parseGames(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Pull-to-refresh: refresh sections or search results depending on mode
  @override
  Future<void> refresh() async {
    if (isSearchMode.value) {
      await _fetchGames(reset: true);
    } else {
      await fetchPersonalizedGames();
    }
  }

  // ── Fetch filters ───────────────────────────────────────────────────────

  Future<void> _fetchFilters() async {
    filtersLoading.value = true;
    try {
      final response = await _repository.getGameFilters();
      if (response['success'] == true) {
        genres.value = List<String>.from(response['genres'] ?? []);
        sourceTypes.value = List<String>.from(response['sourceTypes'] ?? []);
        platforms.value = List<String>.from(response['platforms'] ?? []);
      }
    } catch (_) {
      // Silently fail — filters are optional
    } finally {
      filtersLoading.value = false;
    }
  }

  // ── Search / Paginated fetch ────────────────────────────────────────────

  Future<void> _fetchGames({bool reset = false}) async {
    if (reset) {
      currentPage.value = 1;
      hasMore.value = true;
      searchLoading.value = true;
      searchResults.clear();
    } else {
      if (!hasMore.value || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }

    searchError.value = '';

    try {
      final response = await _repository.searchPersonalizedGames(
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        type: selectedType.value.isEmpty ? null : selectedType.value,
        genre: selectedGenre.value.isEmpty ? null : selectedGenre.value,
        page: currentPage.value,
        limit: 20,
      );

      if (response['success'] == true) {
        final items = response['items'] as List<dynamic>? ?? [];
        final newGames = items
            .map((e) => Game.fromJson(e as Map<String, dynamic>))
            .toList();

        if (reset) {
          searchResults.value = newGames;
        } else {
          searchResults.addAll(newGames);
        }

        totalPages.value = response['totalPages'] ?? 1;
        totalCount.value = response['total'] ?? 0;
        hasMore.value = currentPage.value < totalPages.value;
        currentPage.value++;
      } else {
        searchError.value = 'حدث خطأ في تحميل البيانات';
      }
    } catch (e) {
      searchError.value = 'تعذر الاتصال بالخادم';
    } finally {
      searchLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  // ── Public actions ──────────────────────────────────────────────────────

  /// Enter search mode with optional pre-selected filters and section title
  void enterSearchMode({
    String? title,
    String? type,
    String? genre,
    String? search,
  }) {
    if (title != null) sectionTitle.value = title;
    if (type != null) selectedType.value = type;
    if (genre != null) selectedGenre.value = genre;
    if (search != null) searchQuery.value = search;
    isSearchMode.value = true;
    _fetchGames(reset: true);
  }

  /// Exit search mode and return to sections
  void exitSearchMode() {
    isSearchMode.value = false;
    searchQuery.value = '';
    selectedType.value = '';
    selectedGenre.value = '';
    searchResults.clear();
    searchError.value = '';
  }

  /// Load next page (infinite scroll)
  Future<void> loadMore() => _fetchGames(reset: false);

  /// Update search query and reload
  void onSearchChanged(String value) {
    searchQuery.value = value;
    _fetchGames(reset: true);
  }

  /// Update type filter and reload
  void onTypeChanged(String type) {
    if (selectedType.value == type) {
      selectedType.value = '';
    } else {
      selectedType.value = type;
    }
    _fetchGames(reset: true);
  }

  /// Update genre filter and reload
  void onGenreChanged(String genre) {
    if (selectedGenre.value == genre) {
      selectedGenre.value = '';
    } else {
      selectedGenre.value = genre;
    }
    _fetchGames(reset: true);
  }

  /// Clear all filters and search query
  void clearFilters() {
    searchQuery.value = '';
    selectedType.value = '';
    selectedGenre.value = '';
    _fetchGames(reset: true);
  }
}

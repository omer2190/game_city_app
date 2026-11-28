import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../data/repositories/games_repository.dart';

/// Generic paginated games list used by the dashboard "عرض المزيد" buttons.
///
/// The list type and title are read from [Get.arguments] when they are not
/// passed to the constructor, e.g.
/// `Get.toNamed(AppRoutes.gamesList, arguments: {'type': 'giveaways', ...})`.
class GamesListController extends GetxController {
  GamesListController({String? type, String? title})
    : _type = type ?? _argType ?? '',
      _title = title ?? _argTitle ?? '';

  static const int _pageSize = 20;

  final GamesRepository _repository = GamesRepository();

  final String _type;
  final String _title;

  var games = <Game>[].obs;
  var isLoading = true.obs;
  var isLoadingMore = false.obs;
  var errorMessage = ''.obs;
  var hasMore = true.obs;
  var currentPage = 1.obs;

  String get type => _type;
  String get title => _title.isEmpty ? 'الألعاب' : _title;

  static String? get _argType {
    final args = Get.arguments;
    if (args is Map && args['type'] != null) {
      return args['type'].toString();
    }
    return null;
  }

  static String? get _argTitle {
    final args = Get.arguments;
    if (args is Map && args['title'] != null) {
      return args['title'].toString();
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  /// Loads the first page. Named `reload` because [GetxController] already
  /// defines `refresh`.
  Future<void> reload() async {
    isLoading.value = true;
    errorMessage.value = '';
    currentPage.value = 1;
    hasMore.value = true;

    try {
      final response = await _repository.searchPersonalizedGames(
        type: _type.isEmpty ? null : _type,
        page: 1,
        limit: _pageSize,
      );

      if (response['success'] == true) {
        games.assignAll(_parse(response['items']));
        final totalPages = (response['totalPages'] as num?)?.toInt() ?? 1;
        hasMore.value = 1 < totalPages;
      } else {
        errorMessage.value = 'تعذر تحميل الألعاب';
      }
    } catch (_) {
      errorMessage.value = 'تعذر الاتصال بالخادم';
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the next page (infinite scroll).
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;
    final nextPage = currentPage.value + 1;

    try {
      final response = await _repository.searchPersonalizedGames(
        type: _type.isEmpty ? null : _type,
        page: nextPage,
        limit: _pageSize,
      );

      if (response['success'] == true) {
        final loaded = _parse(response['items']);
        if (loaded.isEmpty) {
          hasMore.value = false;
        } else {
          games.addAll(loaded);
          currentPage.value = nextPage;
          final totalPages =
              (response['totalPages'] as num?)?.toInt() ?? nextPage;
          hasMore.value = nextPage < totalPages;
        }
      } else {
        hasMore.value = false;
      }
    } catch (_) {
      // Keep the current list; the next scroll retries.
    } finally {
      isLoadingMore.value = false;
    }
  }

  List<Game> _parse(dynamic items) {
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

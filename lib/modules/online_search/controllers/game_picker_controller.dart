import 'dart:async';

import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../data/repositories/game_status_repository.dart';
import '../../../data/repositories/games_repository.dart';
import '../../games/controllers/game_membership_controller.dart';

/// The lists the player-search game picker can browse.
enum GamePickerSource { myGames, library, playNow, wishlist, liked, completed }

extension GamePickerSourceLabel on GamePickerSource {
  String get label => switch (this) {
    GamePickerSource.myGames => 'ألعابي',
    GamePickerSource.library => 'المكتبة',
    GamePickerSource.playNow => 'العب الآن',
    GamePickerSource.wishlist => 'المفضلة',
    GamePickerSource.liked => 'أحببتها',
    GamePickerSource.completed => 'المكتملة',
  };

  String get emptyMessage => switch (this) {
    GamePickerSource.myGames =>
      'لم تضف أي ألعاب بعد.\nأضف ألعاباً إلى «العب الآن» أو «المفضلة» أو «أحببتها» أو «المكتملة».',
    GamePickerSource.library => 'لا توجد ألعاب مطابقة',
    GamePickerSource.playNow => 'لا توجد ألعاب في «العب الآن» بعد.',
    GamePickerSource.wishlist => 'لا توجد ألعاب في «المفضلة» بعد.',
    GamePickerSource.liked => 'لم تحبّ أي لعبة بعد.',
    GamePickerSource.completed => 'لا توجد ألعاب مكتملة بعد.',
  };
}

/// Game selector used by the player search page.
///
/// The first tabs show the games the user already added («ألعابي», «العب الآن»,
/// «المفضلة», «أحببتها», «المكتملة»), and the last tab browses the full
/// library with pagination.
class GamePickerController extends GetxController {
  final GamesRepository _repository = GamesRepository();
  final GameStatusRepository _statusRepository = GameStatusRepository();

  static const int _pageSize = 20;

  /// Currently displayed tab.
  final source = GamePickerSource.myGames.obs;

  final games = <Game>[].obs;
  final isLoading = true.obs;
  final isLoadingMore = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final hasMore = true.obs;

  /// Untouched user list, used for instant client-side search.
  List<Game> _userGamesAll = const [];

  int _currentPage = 1;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void selectSource(GamePickerSource next) {
    if (source.value == next) return;
    source.value = next;
    reload();
  }

  /// Debounced search entry point wired to the text field.
  void onSearchChanged(String value) {
    searchQuery.value = value;

    if (source.value == GamePickerSource.library) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 350), reload);
    } else {
      _applyLocalSearch();
    }
  }

  Future<void> reload() async {
    if (source.value == GamePickerSource.library) {
      return _reloadLibrary();
    }
    return _loadUserGames();
  }

  // ── Full library (paginated) ────────────────────────────────────────────

  Future<void> _reloadLibrary() async {
    isLoading.value = true;
    errorMessage.value = '';
    _currentPage = 1;
    hasMore.value = true;

    try {
      final response = await _repository.getGames(
        type: 'library',
        page: 1,
        limit: _pageSize,
        search: searchQuery.value.trim(),
      );

      if (response['success'] == true) {
        final items = _parse(response['items']);
        games.assignAll(items);
        final total = (response['total'] as num?)?.toInt() ?? items.length;
        hasMore.value = items.length < total;
      } else {
        errorMessage.value = 'تعذر تحميل الألعاب';
      }
    } catch (_) {
      errorMessage.value = 'تعذر الاتصال بالخادم';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (source.value != GamePickerSource.library) return;
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;
    final nextPage = _currentPage + 1;

    try {
      final response = await _repository.getGames(
        type: 'library',
        page: nextPage,
        limit: _pageSize,
        search: searchQuery.value.trim(),
      );

      if (response['success'] == true) {
        final loaded = _parse(response['items']);
        if (loaded.isEmpty) {
          hasMore.value = false;
        } else {
          games.addAll(loaded);
          _currentPage = nextPage;
          final total = (response['total'] as num?)?.toInt();
          hasMore.value = total != null
              ? games.length < total
              : loaded.length >= _pageSize;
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

  // ── User-added games (play now / wishlist / liked / completed) ──────────

  Future<void> _loadUserGames() async {
    isLoading.value = true;
    errorMessage.value = '';
    hasMore.value = false;
    _currentPage = 1;
    games.clear();

    try {
      final lists = <List<Game>>[];

      if (source.value == GamePickerSource.myGames ||
          source.value == GamePickerSource.playNow) {
        lists.add(await _safe(playNowGames));
      }
      if (source.value == GamePickerSource.myGames ||
          source.value == GamePickerSource.wishlist) {
        lists.add(await _safe(wishlistGames));
      }
      if (source.value == GamePickerSource.myGames ||
          source.value == GamePickerSource.liked) {
        lists.add(
          await _safe(() => _statusRepository.getMyGamesByStatus('liked')),
        );
      }
      if (source.value == GamePickerSource.myGames ||
          source.value == GamePickerSource.completed) {
        lists.add(
          await _safe(() => _statusRepository.getMyGamesByStatus('completed')),
        );
      }

      _userGamesAll = _dedupe(lists.expand((list) => list));
      games.assignAll(_applyQuery(_userGamesAll));
    } catch (_) {
      errorMessage.value = 'تعذر تحميل ألعابك';
    } finally {
      isLoading.value = false;
    }
  }

  /// «العب الآن» games from the shared membership controller.
  Future<List<Game>> playNowGames() async {
    final membership = _membership;
    if (membership == null) return const [];
    if (membership.playNowGames.isEmpty) {
      await membership.refreshPlayNow();
    }
    return membership.playNowGames.toList();
  }

  /// «المفضلة» games from the shared membership controller.
  Future<List<Game>> wishlistGames() async {
    final membership = _membership;
    if (membership == null) return const [];
    if (membership.wishlistGames.isEmpty) {
      await membership.refreshWishlist();
    }
    return membership.wishlistGames.toList();
  }

  GameMembershipController? get _membership =>
      Get.isRegistered<GameMembershipController>()
      ? Get.find<GameMembershipController>()
      : null;

  Future<List<Game>> _safe(Future<List<Game>> Function() load) async {
    try {
      return await load();
    } catch (_) {
      return const [];
    }
  }

  void _applyLocalSearch() {
    games.assignAll(_applyQuery(_userGamesAll));
  }

  List<Game> _applyQuery(List<Game> list) {
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return list;
    return list
        .where((game) => (game.title ?? '').toLowerCase().contains(query))
        .toList();
  }

  List<Game> _dedupe(Iterable<Game> items) {
    final seen = <String>{};
    final result = <Game>[];
    for (final game in items) {
      final id = game.id;
      if (id == null || id.isEmpty) continue;
      if (!seen.add(id)) continue;
      result.add(game);
    }
    return result;
  }

  List<Game> _parse(dynamic items) {
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

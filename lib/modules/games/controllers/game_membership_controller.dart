import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/network/api_client.dart';
import '../../../core/values/api_constants.dart';
import '../../../data/models/game_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/game_status_repository.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../../routes/app_routes.dart';

/// Single source of truth for the per-game membership flags:
/// «العب الآن», «المفضلة», «أحببت», «مكتملة».
///
/// The backend returns a `userState` object on every game payload. This
/// controller merges those payloads, keeps the id sets that the badges read,
/// and performs optimistic toggles with rollback on failure.
class GameMembershipController extends GetxController {
  final ApiClient _apiClient = ApiClient();
  final AuthRepository _authRepository = AuthRepository();
  final WishlistRepository _wishlistRepository = WishlistRepository();
  final GameStatusRepository _statusRepository = GameStatusRepository();
  final GetStorage _storage = GetStorage();

  /// Full "العب الآن" library (the tab + the profile shelf).
  final playNowGames = <Game>[].obs;

  /// Full wishlist (the "المفضلة" tab).
  final wishlistGames = <Game>[].obs;

  final playNowIds = <String>{}.obs;
  final wishlistIds = <String>{}.obs;
  final likedIds = <String>{}.obs;
  final completedIds = <String>{}.obs;

  final isLoading = false.obs;
  final _busy = <String>{}.obs;

  bool get isLoggedIn => _storage.read('token') != null;

  @override
  void onInit() {
    super.onInit();
    // Warm the flags up once the app starts with an existing session.
    if (isLoggedIn) {
      Future.microtask(refreshAll);
    }
  }

  /// Whether a toggle request for [gameId] is still in flight.
  bool isBusy(String? gameId) => gameId != null && _busy.contains(gameId);

  // ── Reading state ────────────────────────────────────────────────────────

  GameUserState stateOf(String? gameId) {
    if (gameId == null || gameId.isEmpty) return GameUserState.empty;
    return GameUserState(
      inPlayNow: playNowIds.contains(gameId),
      inWishlist: wishlistIds.contains(gameId),
      liked: likedIds.contains(gameId),
      completed: completedIds.contains(gameId),
    );
  }

  /// Merges a single game payload (usually from a list endpoint).
  void applyGame(Game? game) => applyAll(game == null ? const [] : [game]);

  /// Merges every `userState` found in [games] into the local id sets.
  void applyAll(Iterable<Game> games) {
    var changed = false;

    for (final game in games) {
      final id = game.id;
      final state = game.userState;
      if (id == null || state == null) continue;

      changed = _sync(playNowIds, id, state.inPlayNow) || changed;
      changed = _sync(wishlistIds, id, state.inWishlist) || changed;
      changed = _sync(likedIds, id, state.liked) || changed;
      changed = _sync(completedIds, id, state.completed) || changed;
    }

    if (changed) {
      playNowIds.refresh();
      wishlistIds.refresh();
      likedIds.refresh();
      completedIds.refresh();
    }
  }

  bool _sync(RxSet<String> target, String id, bool value) {
    if (value) {
      if (target.contains(id)) return false;
      target.add(id);
      return true;
    }
    if (!target.contains(id)) return false;
    target.remove(id);
    return true;
  }

  /// Sets individual flags without a network call (e.g. after a screen already
  /// fetched the status itself).
  void setFlags(
    String? gameId, {
    bool? inPlayNow,
    bool? inWishlist,
    bool? liked,
    bool? completed,
  }) {
    if (gameId == null || gameId.isEmpty) return;

    var changed = false;
    if (inPlayNow != null) {
      changed = _sync(playNowIds, gameId, inPlayNow) || changed;
    }
    if (inWishlist != null) {
      changed = _sync(wishlistIds, gameId, inWishlist) || changed;
    }
    if (liked != null) {
      changed = _sync(likedIds, gameId, liked) || changed;
    }
    if (completed != null) {
      changed = _sync(completedIds, gameId, completed) || changed;
    }

    if (changed) {
      playNowIds.refresh();
      wishlistIds.refresh();
      likedIds.refresh();
      completedIds.refresh();
    }
  }

  /// Replaces the whole local state with [games] (used by list screens so a
  /// removed entry disappears from the badges too).
  void applyAuthoritative(Iterable<Game> games, GameListKind kind) {
    final list = games.toList();
    switch (kind) {
      case GameListKind.playNow:
        playNowGames.assignAll(list);
        playNowIds.assignAll(list.map((g) => g.id).whereType<String>());
      case GameListKind.wishlist:
        wishlistGames.assignAll(list);
        wishlistIds.assignAll(list.map((g) => g.id).whereType<String>());
    }
  }

  // ── Loading ──────────────────────────────────────────────────────────────

  /// Loads the three lists in parallel. Safe to call when signed out.
  Future<void> refreshAll({bool force = false}) async {
    if (!isLoggedIn) return;
    if (isLoading.value && !force) return;

    isLoading.value = true;
    try {
      await Future.wait([
        refreshPlayNow(),
        refreshWishlist(),
        refreshStatuses(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshPlayNow() async {
    if (!isLoggedIn) return;
    try {
      const pageSize = 50;
      final all = <Game>[];
      var page = 1;
      var totalPages = 1;

      do {
        final uri = Uri.parse(
          ApiConstants.myPlayNow,
        ).replace(queryParameters: {'page': '$page', 'limit': '$pageSize'});
        final response = await _apiClient.get(uri.toString());
        if (response is! Map<String, dynamic> || response['success'] != true) {
          break;
        }

        final items = response['items'];
        if (items is List) {
          all.addAll(
            items.whereType<Map>().map(
              (e) => Game.fromJson(Map<String, dynamic>.from(e)),
            ),
          );
        }

        totalPages = (response['totalPages'] as num?)?.toInt() ?? 1;
        page++;
      } while (page <= totalPages && page <= 10);

      playNowGames.assignAll(all);
      playNowIds.assignAll(all.map((g) => g.id).whereType<String>());
    } catch (_) {
      // Keep whatever is already loaded; the next refresh retries.
    }
  }

  Future<void> refreshWishlist() async {
    if (!isLoggedIn) return;
    try {
      final entries = await _wishlistRepository.getMyWishlist();
      final games = entries.map((e) => e.game).toList();
      wishlistGames.assignAll(games);
      wishlistIds.assignAll(games.map((g) => g.id).whereType<String>());
    } catch (_) {
      // Ignore: badges fall back to the previously known state.
    }
  }

  Future<void> refreshStatuses() async {
    if (!isLoggedIn) return;
    try {
      final statuses = await _statusRepository.getMyStatuses();
      likedIds.assignAll(
        statuses.entries.where((e) => e.value.liked).map((e) => e.key),
      );
      completedIds.assignAll(
        statuses.entries.where((e) => e.value.completed).map((e) => e.key),
      );
    } catch (_) {
      // Ignore.
    }
  }

  // ── Toggles ──────────────────────────────────────────────────────────────

  Future<void> togglePlayNow(Game game) async {
    final id = game.id;
    if (id == null) return;
    if (!_ensureLoggedIn()) return;
    if (isBusy(id)) return;

    final wasIn = playNowIds.contains(id);
    _busy.add(id);

    // Optimistic update.
    if (wasIn) {
      playNowIds.remove(id);
      playNowGames.removeWhere((g) => g.id == id);
    } else {
      playNowIds.add(id);
      if (!playNowGames.any((g) => g.id == id)) {
        playNowGames.insert(0, game.copyWithUserState(stateOf(id)));
      }
    }
    playNowIds.refresh();

    try {
      final response = wasIn
          ? await _authRepository.removeGameFromPlayNow(id)
          : await _authRepository.addGameToPlayNow(id);

      final ids = (response['playNow'] as List?)
          ?.map((e) => e.toString())
          .toList();
      if (ids != null) {
        playNowIds.assignAll(ids);
        playNowGames.removeWhere((g) => g.id != null && !ids.contains(g.id));
        playNowIds.refresh();
      }
    } catch (_) {
      // Rollback.
      if (wasIn) {
        playNowIds.add(id);
      } else {
        playNowIds.remove(id);
        playNowGames.removeWhere((g) => g.id == id);
      }
      playNowIds.refresh();
      Get.snackbar('خطأ', 'تعذر تحديث قائمة العب الآن');
    } finally {
      _busy.remove(id);
    }
  }

  Future<void> toggleWishlist(Game game) => toggleWishlistById(game.id, game);

  /// Adds/removes [gameId] from the wishlist. [game] is optional; when given it
  /// is appended to the local list immediately for a snappy UI.
  Future<void> toggleWishlistById(String? gameId, [Game? game]) async {
    if (gameId == null || gameId.isEmpty) return;
    if (!_ensureLoggedIn()) return;
    if (isBusy(gameId)) return;

    final wasIn = wishlistIds.contains(gameId);
    _busy.add(gameId);

    if (wasIn) {
      wishlistIds.remove(gameId);
      wishlistGames.removeWhere((g) => g.id == gameId);
    } else {
      wishlistIds.add(gameId);
      if (game != null && !wishlistGames.any((g) => g.id == gameId)) {
        wishlistGames.insert(0, game.copyWithUserState(stateOf(gameId)));
      }
    }
    wishlistIds.refresh();

    try {
      final response = await _wishlistRepository.toggleWishlist(gameId);
      if (response['success'] != true) {
        throw ApiException('تعذر تحديث المفضلة');
      }
      // The backend also reports the resulting flag; trust it when present.
      final added = response['added'];
      if (added is bool && added != !wasIn) {
        if (added) {
          wishlistIds.add(gameId);
        } else {
          wishlistIds.remove(gameId);
          wishlistGames.removeWhere((g) => g.id == gameId);
        }
        wishlistIds.refresh();
      }
    } catch (_) {
      if (wasIn) {
        wishlistIds.add(gameId);
      } else {
        wishlistIds.remove(gameId);
        wishlistGames.removeWhere((g) => g.id == gameId);
      }
      wishlistIds.refresh();
      Get.snackbar('خطأ', 'تعذر تحديث المفضلة');
    } finally {
      _busy.remove(gameId);
    }
  }

  /// Toggles `liked` or `completed` for [game].
  Future<void> toggleStatus(Game game, String action) async {
    final id = game.id;
    if (id == null) return;
    if (!_ensureLoggedIn()) return;
    if (isBusy(id)) return;

    final target = action == 'completed' ? completedIds : likedIds;
    final wasOn = target.contains(id);
    _busy.add(id);

    if (wasOn) {
      target.remove(id);
    } else {
      target.add(id);
    }
    target.refresh();

    try {
      final status = await _statusRepository.toggle(id, action);
      if (status.liked) {
        likedIds.add(id);
      } else {
        likedIds.remove(id);
      }
      if (status.completed) {
        completedIds.add(id);
      } else {
        completedIds.remove(id);
      }
      likedIds.refresh();
      completedIds.refresh();
    } catch (_) {
      if (wasOn) {
        target.add(id);
      } else {
        target.remove(id);
      }
      target.refresh();
      Get.snackbar('خطأ', 'تعذر تحديث حالة اللعبة');
    } finally {
      _busy.remove(id);
    }
  }

  /// Clears every list on logout.
  void clear() {
    playNowGames.clear();
    wishlistGames.clear();
    playNowIds.clear();
    wishlistIds.clear();
    likedIds.clear();
    completedIds.clear();
    _busy.clear();
  }

  bool _ensureLoggedIn() {
    if (isLoggedIn) return true;
    Get.toNamed(AppRoutes.login);
    return false;
  }
}

/// Which list a screen is displaying.
enum GameListKind { playNow, wishlist }

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/network/api_client.dart';
import '../../../core/values/api_constants.dart';
import '../../../data/models/game_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/game_status_repository.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../../routes/app_routes.dart';

/// Single source of truth for the three per-game membership flags:
/// «قائمة الأمنيات» (bookmark), «المفضلة» (heart), «أكملتها» (check).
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

  /// Full «أكملتها» list (the merged play-now library).
  final playNowGames = <Game>[].obs;

  /// Full wishlist («قائمة الأمنيات» tab).
  final wishlistGames = <Game>[].obs;

  /// Full favorites («المفضلة» tab — the liked games).
  final likedGames = <Game>[].obs;

  final playNowIds = <String>{}.obs;
  final wishlistIds = <String>{}.obs;
  final likedIds = <String>{}.obs;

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
    }

    if (changed) {
      playNowIds.refresh();
      wishlistIds.refresh();
      likedIds.refresh();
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

    if (changed) {
      playNowIds.refresh();
      wishlistIds.refresh();
      likedIds.refresh();
    }
  }

  /// Replaces the whole local state with [games] (used by list screens so a
  /// removed entry disappears from the badges too).
  void applyAuthoritative(Iterable<Game> games, GameListKind kind) {
    final list = games.toList();
    final ids = list.map((g) => g.id).whereType<String>();
    switch (kind) {
      case GameListKind.playNow:
        playNowGames.assignAll(list);
        playNowIds.assignAll(ids);
      case GameListKind.wishlist:
        wishlistGames.assignAll(list);
        wishlistIds.assignAll(ids);
      case GameListKind.liked:
        likedGames.assignAll(list);
        likedIds.assignAll(ids);
    }
  }

  // ── Loading ──────────────────────────────────────────────────────────────

  /// Loads the three lists in parallel. Safe to call when signed out.
  Future<void> refreshAll({bool force = false}) async {
    if (!isLoggedIn) return;
    if (isLoading.value && !force) return;

    isLoading.value = true;
    try {
      await Future.wait([refreshPlayNow(), refreshWishlist(), refreshLiked()]);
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

  Future<void> refreshLiked() async {
    if (!isLoggedIn) return;
    try {
      final games = await _statusRepository.getMyLikedGames();
      likedGames.assignAll(games);
      likedIds.assignAll(games.map((g) => g.id).whereType<String>());
    } catch (_) {
      // Ignore: badges fall back to the previously known state.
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
      Get.snackbar('خطأ', 'تعذر تحديث قائمة أكملتها');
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
        throw ApiException('تعذر تحديث قائمة الأمنيات');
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
      Get.snackbar('خطأ', 'تعذر تحديث قائمة الأمنيات');
    } finally {
      _busy.remove(gameId);
    }
  }

  /// Toggles «المفضلة» (liked) for [game].
  Future<void> toggleLiked(Game game) async {
    final id = game.id;
    if (id == null) return;
    if (!_ensureLoggedIn()) return;
    if (isBusy(id)) return;

    final wasOn = likedIds.contains(id);
    _busy.add(id);

    if (wasOn) {
      likedIds.remove(id);
      likedGames.removeWhere((g) => g.id == id);
    } else {
      likedIds.add(id);
      if (!likedGames.any((g) => g.id == id)) {
        likedGames.insert(0, game.copyWithUserState(stateOf(id)));
      }
    }
    likedIds.refresh();

    try {
      final status = await _statusRepository.toggleLiked(id);
      _sync(likedIds, id, status.liked);
      _sync(playNowIds, id, status.inPlayNow);
      if (!status.liked) likedGames.removeWhere((g) => g.id == id);
      likedIds.refresh();
      playNowIds.refresh();
    } catch (_) {
      if (wasOn) {
        likedIds.add(id);
      } else {
        likedIds.remove(id);
        likedGames.removeWhere((g) => g.id == id);
      }
      likedIds.refresh();
      Get.snackbar('خطأ', 'تعذر تحديث المفضلة');
    } finally {
      _busy.remove(id);
    }
  }

  /// Clears every list on logout.
  void clear() {
    playNowGames.clear();
    wishlistGames.clear();
    likedGames.clear();
    playNowIds.clear();
    wishlistIds.clear();
    likedIds.clear();
    _busy.clear();
  }

  bool _ensureLoggedIn() {
    if (isLoggedIn) return true;
    Get.toNamed(AppRoutes.login);
    return false;
  }
}

/// Which list a screen is displaying.
enum GameListKind { playNow, wishlist, liked }

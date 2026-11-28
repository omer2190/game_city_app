import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../core/values/level_assets.dart';
import '../../../core/values/profile_xp_parser.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/profile_favorite_model.dart';
import '../../../data/models/profile_interaction_model.dart';
import '../../../data/models/profile_stats_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/game_status_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/repositories/social_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../community/controllers/friends_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';

/// Supplies the profile page (owner **and** visitor) with stats, favorites and
/// the last interaction.
///
/// Remote data comes from the three profile endpoints; anything missing is
/// filled from data the app already holds (auth profile, wishlist, play-now,
/// friends list). Nothing is ever invented — counters without a real source
/// stay `null` and the UI hides them.
class ProfileController extends GetxController {
  ProfileController({required this.userId, this.isOwner = false});

  /// User id, or the literal `me` for the signed-in user.
  final String userId;

  /// Whether the page belongs to the signed-in user.
  final bool isOwner;

  final ProfileRepository _profileRepository = ProfileRepository();
  final GameStatusRepository _statusRepository = GameStatusRepository();
  final SocialRepository _socialRepository = SocialRepository();

  final stats = Rxn<ProfileStats>();
  final favorites = <ProfileFavorite>[].obs;
  final lastInteraction = Rxn<ProfileInteraction>();

  final isLoading = false.obs;
  final isLoadingFavorites = false.obs;

  bool _loaded = false;

  /// Whether [load] already ran at least once.
  bool get isLoaded => _loaded;

  @override
  void onInit() {
    super.onInit();
    // The visitor controller needs the fetched user, so its shell triggers the
    // first load once the profile is available.
    if (isOwner) load();
  }

  /// Loads everything once; pass [force] to re-fetch (pull to refresh).
  Future<void> load({UserModel? user, bool force = false}) async {
    if (_loaded && !force) return;

    final resolvedUser = user ?? _currentUser();

    // Wait for the signed-in user so the local XP / level fallback is accurate.
    if (isOwner && resolvedUser == null && !force) return;

    _loaded = true;

    isLoading.value = true;
    isLoadingFavorites.value = true;

    try {
      final results = await Future.wait<dynamic>([
        _profileRepository.getStats(userId),
        _profileRepository.getFavorites(userId),
        _profileRepository.getLastInteraction(userId),
      ]);

      final remoteStats = results[0] as ProfileStats?;
      final remoteFavorites = results[1] as List<ProfileFavorite>;
      final remoteInteraction = results[2] as ProfileInteraction?;

      stats.value = _mergeStats(remoteStats, _localStats(resolvedUser));

      if (remoteFavorites.isNotEmpty) {
        favorites.assignAll(remoteFavorites);
      } else {
        favorites.assignAll(await _localFavorites(resolvedUser));
      }

      lastInteraction.value = remoteInteraction ?? _lastMessageFallback();
    } catch (e) {
      if (kDebugMode) debugPrint('ProfileController.load failed: $e');
      stats.value = _mergeStats(null, _localStats(resolvedUser));
    } finally {
      isLoading.value = false;
      isLoadingFavorites.value = false;
    }

    // Only reach for the friends endpoint when nothing else provided a count.
    if (isOwner && stats.value?.friendsCount == null) {
      await _fillOwnerFriendCount();
    }
  }

  /// Pull-to-refresh entry point.
  Future<void> reload({UserModel? user}) => load(user: user, force: true);

  UserModel? _currentUser() {
    if (!isOwner) return null;
    if (!Get.isRegistered<AuthController>()) return null;
    return Get.find<AuthController>().userModel.value;
  }

  // ── Stats ────────────────────────────────────────────────────────────────

  ProfileStats? _localStats(UserModel? user) {
    if (user == null) return null;

    final parsed = ProfileXpParser.parse(user.levelProgress);
    final fromPoints = parsed == null
        ? ProfileXpParser.fromPoints(user.points)
        : null;
    final progress = parsed ?? fromPoints;

    return ProfileStats(
      xp: progress?.current,
      xpTarget: progress?.target,
      level: LevelAssets.levelOf(user),
      levelName: _clean(user.levelName),
      levelArabicName: _clean(user.levelArabicName),
    );
  }

  ProfileStats? _mergeStats(ProfileStats? remote, ProfileStats? local) {
    if (remote == null) return local;
    if (local == null) return remote;
    return ProfileStats(
      friendsCount: remote.friendsCount ?? local.friendsCount,
      messagesCount: remote.messagesCount ?? local.messagesCount,
      playHours: remote.playHours ?? local.playHours,
      xp: remote.xp ?? local.xp,
      xpTarget: remote.xpTarget ?? local.xpTarget,
      level: remote.level ?? local.level,
      levelName: remote.levelName ?? local.levelName,
      levelArabicName: remote.levelArabicName ?? local.levelArabicName,
    );
  }

  Future<void> _fillOwnerFriendCount() async {
    try {
      final friends = await _socialRepository.getFriendsList();
      final current = stats.value;
      stats.value = (current ?? const ProfileStats()).copyWith(
        friendsCount: friends.length,
      );
    } catch (_) {
      // Leave the counter hidden.
    }
  }

  // ── Favorites ────────────────────────────────────────────────────────────

  Future<List<ProfileFavorite>> _localFavorites(UserModel? user) async {
    if (isOwner) return _ownerFavorites();
    return _playNowFavorites(user);
  }

  Future<List<ProfileFavorite>> _ownerFavorites() async {
    if (!Get.isRegistered<WishlistController>()) return const [];
    final wishlist = Get.find<WishlistController>().wishlist;
    if (wishlist.isEmpty) return const [];

    final statuses = await _statusRepository.getMyStatuses();

    return wishlist
        .map((entry) {
          final status = statuses[entry.game.id];
          return ProfileFavorite.fromGame(
            entry.game,
            liked: status?.liked ?? false,
            completed: status?.completed ?? false,
            inLibrary: true,
          );
        })
        .where((f) => f.game.id != null)
        .toList();
  }

  List<ProfileFavorite> _playNowFavorites(UserModel? user) {
    final playNow = user?.playNow;
    if (playNow == null || playNow.isEmpty) return const [];

    final games = <ProfileFavorite>[];
    for (final item in playNow) {
      if (item is Map) {
        final game = Game.fromJson(Map<String, dynamic>.from(item));
        if (game.id != null) {
          games.add(ProfileFavorite.fromGame(game, inLibrary: true));
        }
      }
    }
    return games;
  }

  // ── Last interaction ─────────────────────────────────────────────────────

  /// Real fallback: the most recent chat message, when the community module is
  /// already loaded. Returns `null` otherwise so the card stays hidden.
  ProfileInteraction? _lastMessageFallback() {
    if (!Get.isRegistered<FriendsController>()) return null;

    final friendsController = Get.find<FriendsController>();
    final messages = friendsController.lastMessages;
    if (messages.isEmpty) return null;

    String? latestRoomId;
    Map<String, dynamic>? latest;
    for (final entry in messages.entries) {
      final timestamp =
          int.tryParse(entry.value['timestamp']?.toString() ?? '') ?? 0;
      final currentTimestamp =
          int.tryParse(latest?['timestamp']?.toString() ?? '') ?? 0;
      if (latest == null || timestamp > currentTimestamp) {
        latest = entry.value;
        latestRoomId = entry.key;
      }
    }

    if (latest == null || latestRoomId == null) return null;

    UserModel? friend;
    for (final candidate in friendsController.friendsList) {
      if (candidate.chatRoomId == latestRoomId) {
        friend = candidate;
        break;
      }
    }

    final timestamp = int.tryParse(latest['timestamp']?.toString() ?? '') ?? 0;
    if (timestamp <= 0) return null;

    return ProfileInteraction(
      type: 'message',
      userName: friend == null
          ? null
          : '${friend.firstName ?? ''} ${friend.lastName ?? ''}'.trim(),
      avatarUrl: friend?.userImage?.isNotEmpty == true
          ? friend!.userImage!.first
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        timestamp > 1000000000000 ? timestamp : timestamp * 1000,
      ),
      text: latest['text']?.toString(),
    );
  }

  static String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    return trimmed;
  }
}

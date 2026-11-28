import 'package:game_city_app/data/models/game_model.dart';
import 'package:game_city_app/data/models/news_model.dart';
import 'package:game_city_app/data/models/user_model.dart';

class HomeDashboardModel {
  final List<Advertisement>? advertisements;
  final List<RandomUser>? randomFriends;
  final List<Game>? latestFreeGames;
  final List<News>? latestNews;
  final List<MatchmakerUser>? randomMatchmakers;
  final List<Game>? wishlistGames;

  // ── Sections used by the redesigned home dashboard ──────────────────────
  /// Top trending news (falls back to [latestNews] on older servers).
  final List<News>? trendingNews;

  /// Games that are on sale right now.
  final List<Game>? discountedGames;

  /// Personalized recommendations ("مقترحة لك").
  final List<Game>? suggestedGames;

  /// Players sharing at least one `playNow` game with the current user.
  final List<MatchmakerUser>? playersWaiting;

  HomeDashboardModel({
    this.advertisements,
    this.randomFriends,
    this.latestFreeGames,
    this.latestNews,
    this.randomMatchmakers,
    this.wishlistGames,
    this.trendingNews,
    this.discountedGames,
    this.suggestedGames,
    this.playersWaiting,
  });

  factory HomeDashboardModel.fromJson(Map<String, dynamic> json) {
    try {
      return HomeDashboardModel(
        advertisements: json['advertisements'] != null
            ? (json['advertisements'] as List)
                  .map((i) => Advertisement.fromJson(i))
                  .toList()
            : null,
        randomFriends: json['randomFriends'] != null
            ? (json['randomFriends'] as List)
                  .map((i) => RandomUser.fromJson(i))
                  .toList()
            : null,
        latestFreeGames: _parseGames(json['latestFreeGames']),
        // New servers send `trendingNews`; keep `latestNews` for old builds.
        latestNews: _parseNews(json['latestNews'] ?? json['trendingNews']),
        randomMatchmakers: _parseMatchmakers(
          json['randomMatchmakers'] ?? json['playersWaiting'],
        ),
        wishlistGames: json['wishlistGames'] != null
            ? (json['wishlistGames'] as List)
                  .map((i) => Game.fromJson(i['game'] ?? i))
                  .toList()
            : null,
        trendingNews: _parseNews(json['trendingNews'] ?? json['latestNews']),
        discountedGames: _parseGames(json['discountedGames']),
        suggestedGames: _parseGames(json['suggestedGames']),
        playersWaiting: _parseMatchmakers(
          json['playersWaiting'] ?? json['randomMatchmakers'],
        ),
      );
    } catch (e) {
      print('Error parsing HomeDashboardModel: $e');
      rethrow;
    }
  }
}

// ─── Parsing helpers ─────────────────────────────────────────────────────────

List<Game>? _parseGames(dynamic value) {
  if (value is! List) return null;
  return value
      .whereType<Map>()
      .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

List<News>? _parseNews(dynamic value) {
  if (value is! List) return null;
  return value
      .whereType<Map>()
      .map((item) => News.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

List<MatchmakerUser>? _parseMatchmakers(dynamic value) {
  if (value is! List) return null;
  return value
      .map((item) {
        if (item is Map && item.containsKey('user')) {
          return MatchmakerUser.fromJson(Map<String, dynamic>.from(item));
        }
        // Legacy format: the item is the user itself, without a game.
        if (item is Map) {
          return MatchmakerUser(
            user: RandomUser.fromJson(Map<String, dynamic>.from(item)),
            game: null,
          );
        }
        return null;
      })
      .whereType<MatchmakerUser>()
      .toList();
}

class Advertisement {
  final String? id;
  final String? imageUrl;
  final String? newsId;
  final DateTime? startDate;
  final DateTime? endDate;

  Advertisement({
    this.id,
    this.imageUrl,
    this.newsId,
    this.startDate,
    this.endDate,
  });

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    return Advertisement(
      id: json['_id'],
      imageUrl: json['imageUrl'],
      newsId: json['newsId'],
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
    );
  }
}

class RandomUser {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? userName;
  final List<String>? userImage;

  RandomUser({
    this.id,
    this.firstName,
    this.lastName,
    this.userName,
    this.userImage,
  });

  factory RandomUser.fromJson(Map<String, dynamic> json) {
    return RandomUser(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      userName: json['userName'],
      userImage: json['userImage'] != null
          ? (json['userImage'] as List).map((e) => e?.toString() ?? '').toList()
          : null,
    );
  }

  String get fullName =>
      [firstName, lastName].where((e) => e != null).join(' ');

  /// Converts this lightweight user object to a full [UserModel].
  UserModel toUserModel() => UserModel(
    id: id,
    userName: userName,
    firstName: firstName,
    lastName: lastName,
    userImage: userImage,
  );
}

class MatchmakerUser {
  final RandomUser? user;
  final Game? game;
  final int sharedGamesCount;

  MatchmakerUser({this.user, this.game, this.sharedGamesCount = 0});

  factory MatchmakerUser.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    return MatchmakerUser(
      user: userJson is Map
          ? RandomUser.fromJson(Map<String, dynamic>.from(userJson))
          : null,
      game: json['game'] is Map
          ? Game.fromJson(Map<String, dynamic>.from(json['game'] as Map))
          : null,
      sharedGamesCount: (json['sharedGamesCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Paginated response of `GET /api/reports/players-waiting`.
class PlayersWaitingResponse {
  final List<MatchmakerUser> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  PlayersWaitingResponse({
    this.items = const [],
    this.page = 1,
    this.limit = 12,
    this.total = 0,
    this.totalPages = 0,
  });

  factory PlayersWaitingResponse.fromJson(Map<String, dynamic> json) {
    return PlayersWaitingResponse(
      items: _parseMatchmakers(json['items']) ?? const [],
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 12,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

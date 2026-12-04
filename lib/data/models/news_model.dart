import 'package:game_city_app/data/models/user_model.dart';

class NewsResponse {
  final List<News>? news;
  final List<NewsType>? newsTypes;
  final int? total;
  final int? page;
  final int? totalPages;
  final int? limit;

  /// Which feed produced this page (`forYou` / `explore`).
  final String? feed;

  /// Whether the backend could personalize the feed from the user's games.
  final bool personalized;

  NewsResponse({
    this.news,
    this.newsTypes,
    this.total,
    this.page,
    this.totalPages,
    this.limit,
    this.feed,
    this.personalized = false,
  });

  factory NewsResponse.fromJson(Map<String, dynamic> json) {
    return NewsResponse(
      news: json['news'] != null
          ? (json['news'] as List).map((i) => News.fromJson(i)).toList()
          : null,
      newsTypes: json['newsTypes'] != null
          ? (json['newsTypes'] as List)
                .map((i) => NewsType.fromJson(i))
                .toList()
          : null,
      total: json['total'],
      page: json['page'],
      totalPages: json['totalPages'],
      limit: json['limit'],
      feed: json['feed']?.toString(),
      personalized: json['personalized'] == true,
    );
  }
}

class NewsType {
  final String? id;
  final String? title;

  NewsType({this.id, this.title});

  factory NewsType.fromJson(Map<String, dynamic> json) {
    return NewsType(id: json['_id'], title: json['title']);
  }
}

class News {
  final String? id;
  final UserModel? userId;
  final String? title;
  final String? contentNew;
  final NewsType? newsType;
  final List<String>? images;

  /// Real article publish date from the source (falls back to [createdAt] on
  /// older records that were imported before the field existed).
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  /// Why this article showed up in the personalized feed.
  /// `null` for explore / non-personalized items.
  final NewsMatch? match;

  News({
    this.id,
    this.userId,
    this.title,
    this.contentNew,
    this.newsType,
    this.images,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.match,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['_id'],
      userId: json['userId'] != null
          ? UserModel.fromJson(json['userId'])
          : null,
      title: json['title'],
      contentNew: json['contentNew'],
      newsType: json['newsType'] != null
          ? NewsType.fromJson(json['newsType'])
          : null,
      images: json['images'] != null
          ? (json['images'] as List).map((e) => e?.toString() ?? '').toList()
          : [],
      publishedAt: json['publishedAt'] != null
          ? DateTime.tryParse(json['publishedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      v: json['__v'],
      match: json['match'] == null ? null : NewsMatch.fromJson(json['match']),
    );
  }
}

/// Relevance metadata attached to a personalized news article.
class NewsMatch {
  const NewsMatch({
    this.gameIds = const [],
    this.gameTitles = const [],
    this.genres = const [],
    this.score = 0,
    this.reasonKey,
  });

  final List<String> gameIds;
  final List<String> gameTitles;
  final List<String> genres;
  final int score;

  /// `play_now` / `wishlist` / `liked` / `completed` / `genre`.
  final String? reasonKey;

  static const NewsMatch empty = NewsMatch();

  bool get hasContent => gameTitles.isNotEmpty || reasonKey != null;

  String? get primaryGameTitle =>
      gameTitles.isNotEmpty ? gameTitles.first : null;

  /// Short Arabic label explaining the match.
  String? get reasonLabel {
    switch (reasonKey) {
      case 'play_now':
        return 'تلعبها الآن';
      case 'wishlist':
        return 'في المفضلة';
      case 'liked':
        return 'أحببتها';
      case 'completed':
        return 'أكملتها';
      case 'genre':
        return genres.isNotEmpty ? genres.first : 'اهتماماتك';
      default:
        return null;
    }
  }

  factory NewsMatch.fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final json = Map<String, dynamic>.from(raw);

    List<String> stringList(Object? value) {
      if (value is! List) return const [];
      return value
          .map((e) => e?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return NewsMatch(
      gameIds: stringList(json['gameIds']),
      gameTitles: stringList(json['gameTitles']),
      genres: stringList(json['genres']),
      score: (json['score'] as num?)?.toInt() ?? 0,
      reasonKey: json['reasonKey']?.toString(),
    );
  }
}

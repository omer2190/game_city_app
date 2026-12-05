import '../../core/network/api_client.dart';
import '../../core/values/api_constants.dart';
import '../models/game_model.dart';

/// حالة اللعبة بالنسبة للمستخدم الحالي: «المفضلة» (liked) و«أكملتها» (inPlayNow).
///
/// `completed` حقل مرادف قديم من الباكند ويساوي `inPlayNow`.
class GameUserStatus {
  final bool liked;
  final bool inPlayNow;

  const GameUserStatus({this.liked = false, this.inPlayNow = false});

  factory GameUserStatus.fromJson(Map<String, dynamic> json) {
    final rawState = json['userState'];
    final state = rawState is Map
        ? Map<String, dynamic>.from(rawState)
        : const <String, dynamic>{};

    return GameUserStatus(
      liked: json['liked'] == true || state['liked'] == true,
      inPlayNow:
          json['inPlayNow'] == true ||
          state['inPlayNow'] == true ||
          json['completed'] == true ||
          state['completed'] == true,
    );
  }

  GameUserStatus copyWith({bool? liked, bool? inPlayNow}) {
    return GameUserStatus(
      liked: liked ?? this.liked,
      inPlayNow: inPlayNow ?? this.inPlayNow,
    );
  }
}

class GameStatusRepository {
  final ApiClient _apiClient = ApiClient();

  /// جلب حالة اللعبة للمستخدم الحالي.
  Future<GameUserStatus> getStatus(String gameId) async {
    final response = await _apiClient.get(ApiConstants.gameStatus(gameId));
    if (response is Map<String, dynamic> && response['success'] == true) {
      final status = response['status'];
      if (status is Map) {
        return GameUserStatus.fromJson(Map<String, dynamic>.from(status));
      }
    }
    return const GameUserStatus();
  }

  /// تبديل «المفضلة» (liked) وتُرجع الحالة الجديدة.
  Future<GameUserStatus> toggleLiked(String gameId) async {
    final response = await _apiClient.post(
      ApiConstants.gameStatus(gameId),
      body: {'action': 'liked'},
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      final status = response['status'];
      if (status is Map) {
        return GameUserStatus.fromJson(Map<String, dynamic>.from(status));
      }
    }
    throw ApiException('تعذر تحديث حالة اللعبة');
  }

  /// جلب كل حالات المستخدم الحالي كخريطة `gameId -> status`.
  ///
  /// يتحمّل غياب الـ endpoint أو أي شكل استجابة مختلف ويرجع خريطة فارغة.
  Future<Map<String, GameUserStatus>> getMyStatuses() async {
    try {
      final response = await _apiClient.get(ApiConstants.myGameStatuses);
      final dynamic data = response is Map<String, dynamic>
          ? (response['data'] ??
                response['items'] ??
                response['statuses'] ??
                response)
          : response;

      final map = <String, GameUserStatus>{};

      if (data is List) {
        for (final item in data) {
          if (item is! Map) continue;
          final m = Map<String, dynamic>.from(item);
          final rawGame = m['game'];
          final rawGameId = m['gameId'];
          final id =
              (rawGameId is Map
                      ? (rawGameId['_id'] ?? rawGameId['id'])
                      : rawGameId ??
                            (rawGame is Map ? rawGame['_id'] : null) ??
                            m['_id'] ??
                            m['id'])
                  ?.toString();
          if (id == null || id.isEmpty) continue;
          map[id] = GameUserStatus.fromJson(m);
        }
      } else if (data is Map) {
        data.forEach((key, value) {
          if (value is Map) {
            map[key.toString()] = GameUserStatus.fromJson(
              Map<String, dynamic>.from(value),
            );
          }
        });
      }

      return map;
    } catch (_) {
      return const {};
    }
  }

  /// جلب الألعاب التي أحبّها المستخدم («المفضلة») ككائنات لعبة كاملة.
  Future<List<Game>> getMyLikedGames() => getMyGamesByStatus('liked');

  /// جلب الألعاب حسب القائمة.
  ///
  /// [type] تقبل `liked` («المفضلة») أو `completed` (مرادف «أكملتها»).
  Future<List<Game>> getMyGamesByStatus(String type) async {
    final uri = Uri.parse(
      ApiConstants.myGameStatuses,
    ).replace(queryParameters: {'type': type});

    final response = await _apiClient.get(uri.toString());
    if (response is! Map<String, dynamic> || response['success'] != true) {
      return const [];
    }

    final items = response['items'];
    if (items is! List) return const [];

    final result = <Game>[];
    for (final item in items) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final rawGame = map['game'] ?? map['gameId'];
      if (rawGame is Map) {
        result.add(Game.fromJson(Map<String, dynamic>.from(rawGame)));
      }
    }
    return result;
  }

  /// تعيين حالة «المفضلة» صراحةً (اختياري).
  Future<GameUserStatus> setLiked(String gameId, {required bool liked}) async {
    final response = await _apiClient.post(
      ApiConstants.gameStatus(gameId),
      body: {'liked': liked},
    );
    if (response is Map<String, dynamic> && response['success'] == true) {
      final status = response['status'];
      if (status is Map) {
        return GameUserStatus.fromJson(Map<String, dynamic>.from(status));
      }
    }
    throw ApiException('تعذر تحديث حالة اللعبة');
  }
}

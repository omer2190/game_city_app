import '../../core/network/api_client.dart';
import '../../core/values/api_constants.dart';
import '../models/game_model.dart';

/// حالة اللعبة بالنسبة للمستخدم الحالي: مكتملة / محبوبة.
class GameUserStatus {
  final bool completed;
  final bool liked;

  const GameUserStatus({this.completed = false, this.liked = false});

  factory GameUserStatus.fromJson(Map<String, dynamic> json) {
    return GameUserStatus(
      completed: json['completed'] == true,
      liked: json['liked'] == true,
    );
  }

  GameUserStatus copyWith({bool? completed, bool? liked}) {
    return GameUserStatus(
      completed: completed ?? this.completed,
      liked: liked ?? this.liked,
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

  /// تبديل حالة واحدة (completed / liked) وتُرجع الحالة الجديدة.
  Future<GameUserStatus> toggle(String gameId, String action) async {
    final response = await _apiClient.post(
      ApiConstants.gameStatus(gameId),
      body: {'action': action},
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

  /// جلب الألعاب التي أكملها أو أحبّها المستخدم ككائنات لعبة كاملة.
  ///
  /// [type] تقبل `completed` أو `liked`.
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

  /// تعيين حالة صريحة (اختياري).
  Future<GameUserStatus> setStatus(
    String gameId, {
    bool? completed,
    bool? liked,
  }) async {
    final body = <String, dynamic>{};
    if (completed != null) body['completed'] = completed;
    if (liked != null) body['liked'] = liked;

    final response = await _apiClient.post(
      ApiConstants.gameStatus(gameId),
      body: body,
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

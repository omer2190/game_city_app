import '../../core/network/api_client.dart';
import '../../core/values/api_constants.dart';
import '../models/profile_favorite_model.dart';
import '../models/profile_interaction_model.dart';
import '../models/profile_stats_model.dart';

/// Reads the profile-only endpoints.
///
/// Every method is tolerant: a missing endpoint (404), an unexpected payload or
/// a network failure resolves to `null` / an empty list so the profile page can
/// fall back to data it already has instead of breaking.
class ProfileRepository {
  final ApiClient _apiClient = ApiClient();

  /// `GET /api/users/:id/profile-stats` — pass `me` for the current user.
  Future<ProfileStats?> getStats(String userId) async {
    try {
      final response = await _apiClient.get(ApiConstants.profileStats(userId));
      final data = _unwrap(response);
      if (data is Map) {
        return ProfileStats.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// `GET /api/users/:id/favorites`
  Future<List<ProfileFavorite>> getFavorites(String userId) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.profileFavorites(userId),
      );
      final data = _unwrap(response);
      final list = _asList(data);
      return list
          .whereType<Map>()
          .map((e) => ProfileFavorite.fromJson(Map<String, dynamic>.from(e)))
          .where((f) => f.game.id != null)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// `GET /api/users/:id/last-interaction`
  Future<ProfileInteraction?> getLastInteraction(String userId) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.profileLastInteraction(userId),
      );
      final data = _unwrap(response);
      if (data is Map) {
        final interaction = ProfileInteraction.fromJson(
          Map<String, dynamic>.from(data),
        );
        return interaction.hasContent ? interaction : null;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Handles `{ success, data }`, `{ data: [...] }` and bare payloads.
  dynamic _unwrap(dynamic response) {
    if (response is Map) {
      final map = Map<String, dynamic>.from(response);
      if (map.containsKey('data')) return map['data'];
      if (map.containsKey('result')) return map['result'];
      if (map.containsKey('favorites')) return map['favorites'];
      return map;
    }
    return response;
  }

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map) {
      for (final key in ['favorites', 'games', 'items', 'results']) {
        final value = data[key];
        if (value is List) return value;
      }
    }
    return const [];
  }
}

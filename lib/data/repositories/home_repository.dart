import '../../core/network/api_client.dart';
import '../../core/values/api_constants.dart';
import '../models/home_dashboard_model.dart';

class HomeRepository {
  final ApiClient _apiClient = ApiClient();

  Future<HomeDashboardModel?> getHomeDashboard() async {
    try {
      final response = await _apiClient.get(ApiConstants.homeDashboard);
      if (response['success'] == true) {
        return HomeDashboardModel.fromJson(response['data']);
      }
      return null;
    } catch (e) {
      print('Error fetching home dashboard: $e');
      rethrow;
    }
  }

  /// Paginated list of players sharing at least one `playNow` game with the
  /// current user — used by the "عرض المزيد" page.
  Future<PlayersWaitingResponse> getPlayersWaiting({
    int page = 1,
    int limit = 12,
  }) async {
    final uri = Uri.parse(ApiConstants.playersWaiting).replace(
      queryParameters: {'page': page.toString(), 'limit': limit.toString()},
    );

    try {
      final response = await _apiClient.get(uri.toString());
      if (response is Map<String, dynamic> && response['success'] == true) {
        final data = response['data'];
        if (data is Map) {
          return PlayersWaitingResponse.fromJson(
            Map<String, dynamic>.from(data),
          );
        }
      }
      return PlayersWaitingResponse(page: page, limit: limit);
    } catch (e) {
      print('Error fetching players waiting: $e');
      rethrow;
    }
  }
}

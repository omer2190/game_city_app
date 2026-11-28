import 'package:get/get.dart';

import '../../../data/models/home_dashboard_model.dart';
import '../../../data/repositories/home_repository.dart';

/// Paginated "لاعبون بانتظار انضمامك" list.
class PlayersWaitingController extends GetxController {
  final HomeRepository _repository = HomeRepository();

  static const int _pageSize = 12;

  var players = <MatchmakerUser>[].obs;
  var isLoading = true.obs;
  var isLoadingMore = false.obs;
  var errorMessage = ''.obs;
  var hasMore = true.obs;
  var currentPage = 1.obs;

  @override
  void onInit() {
    super.onInit();
    reload();
  }

  /// Loads the first page. Named `reload` because [GetxController] already
  /// defines `refresh`.
  Future<void> reload() async {
    isLoading.value = true;
    errorMessage.value = '';
    currentPage.value = 1;
    hasMore.value = true;

    try {
      final response = await _repository.getPlayersWaiting(
        page: 1,
        limit: _pageSize,
      );

      players.assignAll(response.items);
      hasMore.value = 1 < response.totalPages;
    } catch (_) {
      errorMessage.value = 'تعذر الاتصال بالخادم';
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the next page (infinite scroll).
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;
    final nextPage = currentPage.value + 1;

    try {
      final response = await _repository.getPlayersWaiting(
        page: nextPage,
        limit: _pageSize,
      );

      if (response.items.isEmpty) {
        hasMore.value = false;
      } else {
        players.addAll(response.items);
        currentPage.value = nextPage;
        hasMore.value = nextPage < response.totalPages;
      }
    } catch (_) {
      // Keep the current list; the next scroll retries.
    } finally {
      isLoadingMore.value = false;
    }
  }
}

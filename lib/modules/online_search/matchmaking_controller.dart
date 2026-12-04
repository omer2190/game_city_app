import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:game_city_app/core/services/storage_service.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/matchmaking_model.dart';
import '../../../data/repositories/matchmaking_repository.dart';
import '../../../routes/app_routes.dart';

class MatchmakingController extends GetxController {
  final MatchmakingRepository _repository = MatchmakingRepository();

  PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();

  var isLoading = false.obs;
  var isSearching = false.obs;
  var matchFound = false.obs;
  var matchResult = Rxn<MatchResult>();
  var matchedRecords = <MatchmakingRecord>[].obs;

  /// The game picked from the full library for this search.
  var selectedGame = Rxn<Game>();
  var selectedType = 'solo'.obs; // 'solo' or 'team'
  final notesController = TextEditingController();

  String? get selectedGameId => selectedGame.value?.id;

  final GetStorage box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    // Disabled background status check as we no longer use real-time tracking
    // _checkExistingSearch();
    // _initPusher();

    notesController.text = box.read('last_search_note') ?? '';
  }

  /// Opens the full-library picker and stores the game the user chose.
  /// The picker pops with a [Game] result, so the selection is visible
  /// immediately — no app restart needed.
  Future<void> pickGame() async {
    final result = await Get.toNamed(AppRoutes.gamePicker);
    if (result is Game && result.id != null) {
      selectedGame.value = result;
    }
  }

  Future<void> startSearch() async {
    final gameId = selectedGame.value?.id;
    if (gameId == null || gameId.isEmpty) {
      Get.snackbar('تنبيه', 'اختر لعبة أولاً');
      return;
    }

    try {
      isLoading(true);
      box.write('last_search_note', notesController.text);
      final result = await _repository.startSearch(
        gameId: gameId,
        type: selectedType.value,
        notes: notesController.text,
      );

      matchedRecords.value = result;
      isSearching(false);
      matchFound(true);

      if (result.isNotEmpty) {
        Get.snackbar(
          'تم العثور على لاعبين!',
          'لقد تم مطابقتك مع ${result.length} لاعبين',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xff9c27b0).withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to start search: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> cancelSearch() async {
    isSearching(false);
    matchFound(false);
    matchResult.value = null;
    matchedRecords.clear();
  }
}

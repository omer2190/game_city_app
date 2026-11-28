import 'package:get/get.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/wishlist_repository.dart';
import '../../games/controllers/game_membership_controller.dart';

class WishlistController extends GetxController {
  final WishlistRepository _repository = WishlistRepository();

  var isLoading = false.obs;
  var wishlist = <WishlistEntry>[].obs;

  GameMembershipController? get _membership =>
      Get.isRegistered<GameMembershipController>()
      ? Get.find<GameMembershipController>()
      : null;

  @override
  void onInit() {
    super.onInit();
    fetchWishlist();
  }

  Future<void> fetchWishlist() async {
    isLoading.value = true;
    try {
      final items = await _repository.getMyWishlist();
      wishlist.assignAll(items);
      _membership?.applyAuthoritative(
        items.map((entry) => entry.game),
        GameListKind.wishlist,
      );
    } catch (e) {
      // Get.snackbar('Error', 'Failed to fetch wishlist');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleWishlist(String gameId) async {
    final membership = _membership;
    if (membership != null) {
      await membership.toggleWishlistById(gameId);
      await fetchWishlist();
      return;
    }

    try {
      final response = await _repository.toggleWishlist(gameId);
      if (response['success'] == true) {
        // Optimistically update the list if we know the game details
        // or just refresh. Let's refresh for now to be sure we have
        // the correct list structure.
        fetchWishlist();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update wishlist');
    }
  }

  bool isInWishlist(String gameId) {
    final membership = _membership;
    if (membership != null) {
      return membership.stateOf(gameId).inWishlist;
    }
    return wishlist.any((element) => element.game.id == gameId);
  }
}

import 'package:get/get.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/games/controllers/game_membership_controller.dart';
import '../../modules/wishlist/controllers/wishlist_controller.dart';
import '../../modules/notifications/controllers/notifications_controller.dart';
import '../services/app_lifecycle_service.dart';
import '../services/notification_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AppLifecycleService().init(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(GameMembershipController(), permanent: true);
    Get.put(WishlistController(), permanent: true);
    Get.put(NotificationsController(), permanent: true);
    Get.lazyPut(() => NotificationService());
  }
}

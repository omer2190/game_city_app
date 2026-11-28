import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_colors.dart';
import '../../../modules/auth/controllers/auth_controller.dart';
import '../../../modules/notifications/controllers/notifications_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/safe_cached_avatar.dart';

/// Top header used by the game details page.
///
/// Mirrors the app identity header (avatar, name, notifications) and adds a
/// back arrow so the pushed details route can return to the previous screen.
class DetailsHeader extends StatelessWidget {
  const DetailsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());
    final notificationsController = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
        child: Row(
          children: [
            Obx(
              () => SafeCachedAvatar(
                user: authController.userModel.value,
                radius: 22,
                minFrameRadius: 0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Obx(() => _buildUserInfo(authController))),
            _buildNotificationButton(notificationsController),
            IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(AuthController authController) {
    final user = authController.userModel.value;
    final name = '${user?.firstName ?? ''} ${user?.lastName ?? ''}'.trim();
    final username = user?.userName?.trim() ?? '';
    final level = (user?.levelName ?? user?.levelArabicName ?? '')
        .toString()
        .trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty ? 'لاعب' : name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 1),
        Row(
          children: [
            if (username.isNotEmpty)
              Flexible(
                child: Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.detailsMuted,
                    fontSize: 10.5,
                  ),
                ),
              ),
            if (level.isNotEmpty) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.diamond_rounded,
                size: 11,
                color: AppColors.detailsYellow,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  level.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.detailsYellow,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildNotificationButton(NotificationsController controller) {
    return Obx(() {
      final hasUnread = controller.unreadCount > 0;
      return IconButton(
        tooltip: 'الإشعارات',
        onPressed: () => Get.toNamed(AppRoutes.notifications),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 24,
            ),
            if (hasUnread)
              Positioned(
                right: -1,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.detailsYellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

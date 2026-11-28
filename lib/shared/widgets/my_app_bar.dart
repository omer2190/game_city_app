import 'package:flutter/material.dart';
import 'package:game_city_app/modules/auth/controllers/auth_controller.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';
import 'package:get/get.dart';

import '../../core/values/app_breakpoints.dart';
import '../../core/values/app_dimensions.dart';
import '../../modules/notifications/controllers/notifications_controller.dart';
import '../../modules/profile/views/profile_view.dart';
import 'notifications_popup.dart';

AppBar myAppBar(BuildContext context) {
  final theme = Theme.of(context);
  final isDesktop = context.isDesktop;
  final fontSize = AppDimensions.scaledFontSize(context, 14);

  final AuthController authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController());

  final notificationsController = Get.isRegistered<NotificationsController>()
      ? Get.find<NotificationsController>()
      : Get.put(NotificationsController());

  return AppBar(
    elevation: 0,
    // toolbarHeight: 100,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
    title: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 0,
        vertical: isDesktop ? 12 : 33,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (Get.width > AppBreakpoints.mobileBreakpoint) {
                Get.dialog(ProfileView());
              } else {
                Get.toNamed('/profile');
              }
            },
            child: Obx(() {
              final user = authController.userModel.value;
              return SafeCachedAvatar(
                user: user,
                radius: isDesktop ? 26 : 15,
                // Always show the level frame here, even at this size.
                minFrameRadius: 0,
                // backgroundColor: theme.colorScheme.primary,
              );
            }),
          ),
          const SizedBox(width: 12),
          Obx(() {
            final name =
                '${authController.userModel.value!.firstName!} ${authController.userModel.value!.lastName ?? ''}';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: fontSize,
                  ),
                ),
                Text(
                  authController.userModel.value?.userName ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: fontSize - 2,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    ),
    actions: [_NotificationIconButton(controller: notificationsController)],
  );
}

/// A standalone [IconButton] for notifications that holds its own [GlobalKey]
/// so the popup can be positioned accurately relative to the button.
class _NotificationIconButton extends StatefulWidget {
  final NotificationsController controller;
  const _NotificationIconButton({required this.controller});

  @override
  State<_NotificationIconButton> createState() =>
      _NotificationIconButtonState();
}

class _NotificationIconButtonState extends State<_NotificationIconButton> {
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: _key,
      onPressed: () {
        final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
        if (renderBox != null) {
          showNotificationsPopup(
            context,
            renderBox: renderBox,
            controller: widget.controller,
          );
        }
      },
      icon: Stack(
        children: [
          const Icon(Icons.notifications_outlined, color: Colors.white),
          Obx(
            () => widget.controller.unreadCount > 0
                ? Positioned(
                    right: 0,
                    top: -0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 10,
                        minHeight: 10,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

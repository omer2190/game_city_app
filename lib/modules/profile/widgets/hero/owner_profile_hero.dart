import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/values/api_constants.dart';
import '../../../../core/values/level_assets.dart';
import '../../../../data/models/user_model.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../auth/controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../edit_profile_bottom_sheet.dart';
import '../profile_image_pickers.dart';
import '../profile_more_sheet.dart';
import 'profile_hero_actions.dart';
import 'profile_hero_header.dart';

/// Owner profile hero: cover, actions, avatar, identity, XP and counters.
class OwnerProfileHero extends StatelessWidget {
  const OwnerProfileHero({
    super.key,
    required this.user,
    required this.authController,
    required this.profileController,
    this.isLoading = false,
  });

  final UserModel? user;
  final AuthController authController;
  final ProfileController profileController;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    return Obx(() {
      final stats = profileController.stats.value;
      final userModel = user;
      final level = userModel == null
          ? stats?.level
          : LevelAssets.levelOf(userModel) ?? stats?.level;

      return ProfileHeroHeader(
        coverUrl: _coverUrl(userModel),
        avatar: _buildAvatar(context, userModel),
        name: '${userModel?.firstName ?? ''} ${userModel?.lastName ?? ''}'
            .trim(),
        userName: userModel?.userName ?? '',
        bio: userModel?.userProfile?.bio,
        isVerified: userModel?.isVerified == true,
        level: level,
        rankLabel: stats?.levelName ?? userModel?.levelName,
        stats: stats,
        friendsCount: stats?.friendsCount,
        onFriendsTap: () => Get.toNamed('/messages'),
        onBioEdit: () => showEditProfileBottomSheet(
          context,
          authController.user,
          authController,
        ),
        quickActions: [
          ProfileGlassIconButton(
            icon: Icons.mic_none_rounded,
            tooltip: 'البحث عن لاعبين',
            onTap: () => Get.toNamed(AppRoutes.onlineSearch),
          ),
          ProfileGlassIconButton(
            icon: Icons.chat_bubble_outline_rounded,
            tooltip: 'المحادثات',
            onTap: () => Get.toNamed('/messages'),
          ),
          ProfileGlassIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'المزيد',
            onTap: () => showProfileMoreSheet(context, isOwner: true),
          ),
        ],
        actions: ProfileHeroActionRow(
          start: [
            if (canPop)
              ProfileGlassIconButton(
                icon: Icons.arrow_back_rounded,
                matchTextDirection: true,
                tooltip: 'رجوع',
                onTap: () => Get.back(),
              ),
            ProfileGlassIconButton(
              icon: Icons.bolt_rounded,
              tooltip: 'الإشعارات',
              color: cs.primary,
              onTap: () => Get.toNamed(AppRoutes.notifications),
            ),
          ],
          end: [
            ProfileGlassIconButton(
              icon: Icons.settings_rounded,
              tooltip: 'الإعدادات',
              onTap: () => Get.toNamed(AppRoutes.settings),
            ),
            ProfileGlassIconButton(
              icon: Icons.add_a_photo_rounded,
              tooltip: 'تغيير صورة الغلاف',
              onTap: () =>
                  showProfileCoverSourcePicker(context, authController),
            ),
            ProfileGlassIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'تعديل الملف الشخصي',
              onTap: () => showEditProfileBottomSheet(
                context,
                authController.user,
                authController,
              ),
            ),
            ProfileGlassIconButton(
              icon: Icons.ios_share_rounded,
              tooltip: 'نسخ رابط الملف',
              onTap: () => _copyProfileLink(userModel),
            ),
          ],
        ),
      );
    });
  }

  String? _coverUrl(UserModel? userModel) {
    final images = userModel?.userProfile?.bgProfile;
    if (images == null || images.isEmpty) return null;
    return images.first;
  }

  Future<void> _copyProfileLink(UserModel? userModel) async {
    final link = '${ApiConstants.baseUrl}/profile/${userModel?.id ?? ''}';
    await Clipboard.setData(ClipboardData(text: link));
    Get.snackbar(
      'تم النسخ',
      'تم نسخ رابط الملف الشخصي',
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  Widget _buildAvatar(BuildContext context, UserModel? userModel) {
    final cs = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SafeCachedAvatar(
          user: userModel,
          radius: 44,
          backgroundColor: cs.primary.withOpacity(0.25),
        ),
        if (isLoading)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        PositionedDirectional(
          bottom: 0,
          end: 0,
          child: GestureDetector(
            onTap: () => showProfileImageSourcePicker(context, authController),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
                border: Border.all(color: cs.secondary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                Icons.camera_enhance_rounded,
                size: 14,
                color: cs.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

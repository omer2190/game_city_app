import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:game_city_app/core/values/api_constants.dart';
import 'package:game_city_app/core/values/level_assets.dart';
import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/modules/auth/controllers/auth_controller.dart';
import 'package:game_city_app/modules/profile/controllers/profile_controller.dart';
import 'package:game_city_app/modules/profile/widgets/accounts/my_accounts_section.dart';
import 'package:game_city_app/modules/profile/widgets/desktop_banner.dart';
import 'package:game_city_app/modules/profile/widgets/edit_profile_bottom_sheet.dart';
import 'package:game_city_app/modules/profile/widgets/favorites/favorites_section.dart';
import 'package:game_city_app/modules/profile/widgets/hero/profile_hero_actions.dart';
import 'package:game_city_app/modules/profile/widgets/last_interaction_section.dart';
import 'package:game_city_app/modules/profile/widgets/profile_image_pickers.dart';
import 'package:game_city_app/modules/profile/widgets/profile_more_sheet.dart';
import 'package:game_city_app/routes/app_routes.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';

import 'desktop_two_columns.dart';

/// Owner profile body for the desktop dialog.
class OwnerDesktopContent extends StatelessWidget {
  const OwnerDesktopContent({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final profile = Get.find<ProfileController>(tag: 'owner');
    final cs = Theme.of(context).colorScheme;

    return Obx(() {
      final userModel = auth.userModel.value;
      final stats = profile.stats.value;
      final interaction = profile.lastInteraction.value;
      final socialMedia =
          userModel?.socialMedia ?? const <SocialMediaService>[];
      final level = userModel == null
          ? stats?.level
          : LevelAssets.levelOf(userModel) ?? stats?.level;

      if (!profile.isLoaded && userModel != null) {
        Future.microtask(() => profile.load(user: userModel));
      }

      return Column(
        children: [
          DesktopBanner(
            coverUrl: _coverUrl(userModel),
            avatar: _buildAvatar(context, userModel, auth),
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
            ],
            actions: ProfileHeroActionRow(
              start: [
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
                  icon: Icons.edit_outlined,
                  tooltip: 'تعديل الملف الشخصي',
                  onTap: () =>
                      showEditProfileBottomSheet(context, auth.user, auth),
                ),
                ProfileGlassIconButton(
                  icon: Icons.add_a_photo_rounded,
                  tooltip: 'تغيير صورة الغلاف',
                  onTap: () => showProfileCoverSourcePicker(context, auth),
                ),
                ProfileGlassIconButton(
                  icon: Icons.ios_share_rounded,
                  tooltip: 'نسخ رابط الملف',
                  onTap: () => _copyProfileLink(userModel),
                ),
              ],
            ),
          ),
          Expanded(
            child: DesktopTwoColumns(
              left: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FavoritesSection(
                    favorites: profile.favorites,
                    isLoading: profile.isLoadingFavorites.value,
                    onEdit: () =>
                        Get.toNamed(AppRoutes.myGames, arguments: {'tab': 1}),
                    onViewAll: () =>
                        Get.toNamed(AppRoutes.myGames, arguments: {'tab': 1}),
                  ),
                  if (LastInteractionSection.hasData(interaction)) ...[
                    const SizedBox(height: 18),
                    LastInteractionSection(interaction: interaction),
                  ],
                ],
              ),
              right: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MyAccountsSection(
                    accounts: socialMedia,
                    onEdit: () => showProfileMoreSheet(context, isOwner: true),
                  ),
                  const SizedBox(height: 18),
                  _buildMoreCard(context, auth),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  String? _coverUrl(UserModel? userModel) {
    final images = userModel?.userProfile?.bgProfile;
    if (images == null || images.isEmpty) return null;
    return images.first;
  }

  Widget _buildAvatar(
    BuildContext context,
    UserModel? userModel,
    AuthController auth,
  ) {
    final cs = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SafeCachedAvatar(
          user: userModel,
          radius: 42,
          backgroundColor: cs.primary.withOpacity(0.25),
        ),
        PositionedDirectional(
          bottom: 0,
          end: 0,
          child: GestureDetector(
            onTap: () => showProfileImageSourcePicker(context, auth),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
                border: Border.all(color: cs.secondary, width: 2),
              ),
              child: Icon(
                Icons.camera_enhance_rounded,
                size: 13,
                color: cs.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMoreCard(BuildContext context, AuthController auth) {
    return CustomCard(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Column(
        children: [
          _moreTile(
            context,
            icon: Icons.widgets_rounded,
            label: 'كل المعلومات',
            onTap: () => showProfileMoreSheet(context, isOwner: true),
          ),
          _moreTile(
            context,
            icon: Icons.block_rounded,
            label: 'المحظورين',
            onTap: () => Get.toNamed(AppRoutes.blockedUsers),
          ),
          _moreTile(
            context,
            icon: Icons.settings_rounded,
            label: 'الإعدادات',
            onTap: () => Get.toNamed(AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  Widget _moreTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Icon(icon, size: 18, color: cs.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.chevron_left_rounded,
              size: 18,
              color: cs.onSurfaceVariant.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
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
}

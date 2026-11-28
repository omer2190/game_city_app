import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/values/api_constants.dart';
import '../../../core/values/level_assets.dart';
import '../../../data/models/user_model.dart';
import '../../chat/views/chat_view.dart';
import '../../community/controllers/user_profile_controller.dart';
import '../../../shared/widgets/widgets.dart';
import '../controllers/profile_controller.dart';
import 'hero/profile_hero_actions.dart';
import 'hero/profile_hero_header.dart';
import 'profile_more_sheet.dart';
import 'visitor_action_row.dart';

/// Visitor profile hero (mobile / tablet).
class VisitorAppBar extends StatelessWidget {
  const VisitorAppBar({
    super.key,
    required this.user,
    required this.controller,
    required this.profileController,
    this.heroTag,
  });

  final UserModel user;
  final UserProfileController controller;
  final ProfileController profileController;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fullName = [
      user.firstName,
      user.lastName,
    ].where((e) => e != null && e.isNotEmpty).join(' ');

    return Obx(() {
      final stats = profileController.stats.value;
      final level = LevelAssets.levelOf(user) ?? stats?.level;

      return ProfileHeroHeader(
        coverUrl: _coverUrl(),
        avatar: Hero(
          tag: heroTag ?? 'avatar_${user.id}',
          child: SafeCachedAvatar(
            user: user,
            radius: 44,
            backgroundColor: cs.primary.withOpacity(0.25),
          ),
        ),
        name: fullName,
        userName: user.userName ?? '',
        bio: user.userProfile?.bio,
        isVerified: user.isVerified == true,
        level: level,
        rankLabel: stats?.levelName ?? user.levelName,
        stats: stats,
        friendsCount: stats?.friendsCount,
        quickActions: [
          ProfileGlassIconButton(
            icon: Icons.chat_bubble_outline_rounded,
            tooltip: 'إرسال رسالة',
            onTap: () => Get.to(() => ChatView(recipient: user)),
          ),
          ProfileGlassIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'المزيد',
            onTap: () =>
                showProfileMoreSheet(context, isOwner: false, user: user),
          ),
        ],
        bottom: VisitorActionRow(
          controller: controller,
          user: user,
          colorScheme: cs,
        ),
        actions: ProfileHeroActionRow(
          start: [
            ProfileGlassIconButton(
              icon: Icons.arrow_back_rounded,
              matchTextDirection: true,
              tooltip: 'رجوع',
              onTap: () => Get.back(),
            ),
          ],
          end: [
            ProfileGlassIconButton(
              icon: Icons.ios_share_rounded,
              tooltip: 'نسخ رابط الملف',
              onTap: () => _copyProfileLink(),
            ),
            ProfileGlassIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'المزيد',
              onTap: () =>
                  showProfileMoreSheet(context, isOwner: false, user: user),
            ),
          ],
        ),
      );
    });
  }

  String? _coverUrl() {
    final images = user.userProfile?.bgProfile;
    if (images == null || images.isEmpty) return null;
    return images.first;
  }

  Future<void> _copyProfileLink() async {
    final link = '${ApiConstants.baseUrl}/profile/${user.id ?? ''}';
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

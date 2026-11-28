import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:game_city_app/core/values/api_constants.dart';
import 'package:game_city_app/core/values/level_assets.dart';
import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/modules/community/controllers/user_profile_controller.dart';
import 'package:game_city_app/modules/profile/controllers/profile_controller.dart';
import 'package:game_city_app/modules/profile/widgets/accounts/my_accounts_section.dart';
import 'package:game_city_app/modules/profile/widgets/desktop_banner.dart';
import 'package:game_city_app/modules/profile/widgets/favorites/favorites_section.dart';
import 'package:game_city_app/modules/profile/widgets/hero/profile_hero_actions.dart';
import 'package:game_city_app/modules/profile/widgets/last_interaction_section.dart';
import 'package:game_city_app/modules/profile/widgets/profile_more_sheet.dart';
import 'package:game_city_app/modules/profile/widgets/visitor_action_row.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';

import 'desktop_scaffold.dart';
import 'desktop_two_columns.dart';

/// Visitor profile body for the desktop dialog.
class VisitorDesktopShell extends StatefulWidget {
  const VisitorDesktopShell({super.key, required this.userId, this.heroTag});

  final String userId;
  final String? heroTag;

  @override
  State<VisitorDesktopShell> createState() => _VisitorDesktopShellState();
}

class _VisitorDesktopShellState extends State<VisitorDesktopShell> {
  late UserProfileController ctrl;
  late ProfileController profile;

  @override
  void initState() {
    super.initState();
    _bindControllers();
    ctrl.loadUserProfile(widget.userId);
  }

  @override
  void didUpdateWidget(covariant VisitorDesktopShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _bindControllers();
      ctrl.loadUserProfile(widget.userId);
    }
  }

  void _bindControllers() {
    ctrl = Get.isRegistered<UserProfileController>()
        ? Get.find<UserProfileController>()
        : Get.put(UserProfileController());
    profile = Get.isRegistered<ProfileController>(tag: widget.userId)
        ? Get.find<ProfileController>(tag: widget.userId)
        : Get.put(ProfileController(userId: widget.userId), tag: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return DesktopScaffold(
      child: Obx(() {
        if (ctrl.isLoading.value) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: LoadingWidget(message: 'جاري تحميل الملف الشخصي...'),
            ),
          );
        }

        final user = ctrl.user.value;
        if (user == null) {
          return _buildNotFound(cs, hasError: ctrl.hasError.value);
        }

        if (!profile.isLoaded) {
          Future.microtask(() => profile.load(user: user));
        }

        final stats = profile.stats.value;
        final interaction = profile.lastInteraction.value;
        final fullName = [
          user.firstName,
          user.lastName,
        ].where((e) => e != null && e.isNotEmpty).join(' ');
        final level = LevelAssets.levelOf(user) ?? stats?.level;

        return Column(
          children: [
            DesktopBanner(
              coverUrl: _coverUrl(user),
              avatar: Hero(
                tag: widget.heroTag ?? 'avatar_${user.id}',
                child: SafeCachedAvatar(
                  user: user,
                  radius: 42,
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
                  onTap: () => Get.toNamed('/messages'),
                ),
              ],
              bottom: VisitorActionRow(
                controller: ctrl,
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
                    icon: Icons.more_horiz_rounded,
                    tooltip: 'المزيد',
                    onTap: () => showProfileMoreSheet(
                      context,
                      isOwner: false,
                      user: user,
                    ),
                  ),
                  ProfileGlassIconButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'نسخ رابط الملف',
                    onTap: () => _copyProfileLink(user),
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
                      showEdit: false,
                      emptyLabel: 'لا توجد ألعاب مفضلة لعرضها',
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
                      accounts:
                          user.socialMedia ?? const <SocialMediaService>[],
                      showEdit: false,
                    ),
                    const SizedBox(height: 18),
                    CustomCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      child: _moreTile(
                        context,
                        onTap: () => showProfileMoreSheet(
                          context,
                          isOwner: false,
                          user: user,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  String? _coverUrl(UserModel user) {
    final images = user.userProfile?.bgProfile;
    if (images == null || images.isEmpty) return null;
    return images.first;
  }

  Widget _moreTile(BuildContext context, {required VoidCallback onTap}) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            Icon(Icons.widgets_rounded, size: 18, color: cs.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'كل المعلومات',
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

  Future<void> _copyProfileLink(UserModel user) async {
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

  Widget _buildNotFound(ColorScheme cs, {bool hasError = false}) {
    return SizedBox(
      height: 260,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasError ? Icons.cloud_off_rounded : Icons.person_off_outlined,
                size: 56,
                color: cs.onSurfaceVariant.withOpacity(0.4),
              ),
              const SizedBox(height: 12),
              Text(
                hasError
                    ? 'تعذر تحميل الملف الشخصي، تحقق من اتصالك'
                    : 'المستخدم غير موجود',
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => ctrl.loadUserProfile(widget.userId),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('إعادة المحاولة'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: cs.primary,
                  side: BorderSide(color: cs.primary.withOpacity(0.6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

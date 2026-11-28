import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/modules/community/controllers/user_profile_controller.dart';
import 'package:game_city_app/modules/profile/controllers/profile_controller.dart';
import 'package:game_city_app/modules/profile/widgets/accounts/my_accounts_section.dart';
import 'package:game_city_app/modules/profile/widgets/favorites/favorites_section.dart';
import 'package:game_city_app/modules/profile/widgets/last_interaction_section.dart';
import 'package:game_city_app/modules/profile/widgets/profile_footer.dart';
import 'package:game_city_app/modules/profile/widgets/visitor_app_bar.dart';
import 'package:game_city_app/shared/layout_mine.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';

/// Visitor profile body (mobile / tablet).
class VisitorMobileShell extends StatefulWidget {
  const VisitorMobileShell({super.key, required this.userId, this.heroTag});

  final String userId;
  final String? heroTag;

  @override
  State<VisitorMobileShell> createState() => _VisitorMobileShellState();
}

class _VisitorMobileShellState extends State<VisitorMobileShell> {
  late UserProfileController ctrl;
  late ProfileController profile;

  @override
  void initState() {
    super.initState();
    _bindControllers();
    // The previous implementation fetched from `build`; the redesign dropped
    // that call, so the profile never loaded and `user` stayed null.
    ctrl.loadUserProfile(widget.userId);
  }

  @override
  void didUpdateWidget(covariant VisitorMobileShell oldWidget) {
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

    return LayoutMine(
      showAppBar: false,
      fullBleed: true,
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return const LoadingWidget(message: 'جاري تحميل الملف الشخصي...');
        }

        final user = ctrl.user.value;
        if (user == null) {
          return _buildNotFound(cs, hasError: ctrl.hasError.value);
        }

        if (!profile.isLoaded) {
          Future.microtask(() => profile.load(user: user));
        }

        final interaction = profile.lastInteraction.value;

        return RefreshIndicator(
          onRefresh: () async {
            await ctrl.loadUserProfile(widget.userId);
            await profile.reload(user: ctrl.user.value);
          },
          color: cs.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              VisitorAppBar(
                user: user,
                heroTag: widget.heroTag,
                controller: ctrl,
                profileController: profile,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FavoritesSection(
                        favorites: profile.favorites,
                        isLoading: profile.isLoadingFavorites.value,
                        showEdit: false,
                        emptyLabel: 'لا توجد ألعاب مفضلة لعرضها',
                      ),
                      if (LastInteractionSection.hasData(interaction)) ...[
                        const SizedBox(height: 22),
                        LastInteractionSection(interaction: interaction),
                      ],
                      const SizedBox(height: 22),
                      MyAccountsSection(
                        accounts:
                            user.socialMedia ?? const <SocialMediaService>[],
                        showEdit: false,
                      ),
                      const SizedBox(height: 8),
                      const ProfileFooter(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildNotFound(ColorScheme cs, {bool hasError = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasError ? Icons.cloud_off_rounded : Icons.person_off_outlined,
              size: 64,
              color: cs.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              hasError
                  ? 'تعذر تحميل الملف الشخصي، تحقق من اتصالك'
                  : 'المستخدم غير موجود',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurface.withOpacity(0.6),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 20),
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
    );
  }
}

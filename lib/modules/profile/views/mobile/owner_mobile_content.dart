import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:game_city_app/data/models/user_model.dart';
import 'package:game_city_app/modules/auth/controllers/auth_controller.dart';
import 'package:game_city_app/modules/profile/controllers/profile_controller.dart';
import 'package:game_city_app/modules/profile/widgets/accounts/my_accounts_section.dart';
import 'package:game_city_app/modules/profile/widgets/favorites/favorites_section.dart';
import 'package:game_city_app/modules/profile/widgets/hero/owner_profile_hero.dart';
import 'package:game_city_app/modules/profile/widgets/last_interaction_section.dart';
import 'package:game_city_app/modules/profile/widgets/profile_footer.dart';
import 'package:game_city_app/modules/profile/widgets/profile_more_sheet.dart';
import 'package:game_city_app/modules/wishlist/controllers/wishlist_controller.dart';
import 'package:game_city_app/routes/app_routes.dart';

/// Owner profile body (mobile / tablet).
///
/// Layout mirrors the reference design: hero, favorites, last interaction,
/// linked accounts and the footer. Everything else lives in the "المزيد" sheet.
class OwnerMobileContent extends StatelessWidget {
  const OwnerMobileContent({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final profile = Get.find<ProfileController>(tag: 'owner');
    final cs = Theme.of(context).colorScheme;

    return Obx(() {
      final userModel = auth.userModel.value;
      final socialMedia =
          userModel?.socialMedia ?? const <SocialMediaService>[];
      final interaction = profile.lastInteraction.value;

      if (!profile.isLoaded && userModel != null) {
        Future.microtask(() => profile.load(user: userModel));
      }

      return RefreshIndicator(
        onRefresh: () async {
          await auth.refreshProfile();
          await auth.fetchSocialMediaServices();
          await auth.fetchGeneralInfoTypes();
          await auth.loadInvitationData();
          await profile.reload(user: auth.userModel.value);
          if (Get.isRegistered<WishlistController>()) {
            await Get.find<WishlistController>().fetchWishlist();
          }
        },
        color: cs.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            OwnerProfileHero(
              user: userModel,
              authController: auth,
              profileController: profile,
              isLoading: auth.isLoading.value,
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
                      onEdit: () =>
                          Get.toNamed(AppRoutes.myGames, arguments: {'tab': 1}),
                      onViewAll: () =>
                          Get.toNamed(AppRoutes.myGames, arguments: {'tab': 1}),
                    ),
                    const SizedBox(height: 22),
                    if (LastInteractionSection.hasData(interaction)) ...[
                      LastInteractionSection(interaction: interaction),
                      const SizedBox(height: 22),
                    ],
                    MyAccountsSection(
                      accounts: socialMedia,
                      onEdit: () =>
                          showProfileMoreSheet(context, isOwner: true),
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
    });
  }
}

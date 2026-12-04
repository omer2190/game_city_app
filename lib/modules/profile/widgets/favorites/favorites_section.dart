import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/values/app_breakpoints.dart';
import '../../../../core/values/app_dimensions.dart';
import '../../../../data/models/game_model.dart';
import '../../../../data/models/profile_favorite_model.dart';
import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/game_card.dart';
import '../profile_section_header.dart';

/// "المفضلة" section: a responsive poster grid of the user's favorite games.
class FavoritesSection extends StatelessWidget {
  const FavoritesSection({
    super.key,
    required this.favorites,
    this.isLoading = false,
    this.onEdit,
    this.onViewAll,
    this.emptyLabel = 'لا توجد ألعاب في المفضلة بعد',
    this.title = 'المفضلة',
    this.showEdit = true,
  });

  final List<ProfileFavorite> favorites;
  final bool isLoading;
  final VoidCallback? onEdit;
  final VoidCallback? onViewAll;
  final String emptyLabel;
  final String title;
  final bool showEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(
          title: title,
          onEdit: showEdit ? onEdit : null,
          editTooltip: 'إدارة المفضلة',
          actionLabel: onViewAll != null ? 'عرض الكل' : null,
          onAction: onViewAll,
        ),
        const SizedBox(height: 8),
        if (isLoading && favorites.isEmpty)
          _buildSkeleton(context)
        else if (favorites.isEmpty)
          _buildEmpty(context)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final available = constraints.maxWidth;
              final maxColumns = AppDimensions.favoritesGridCrossAxisCount(
                context,
              );
              final fitted = (available / 104).floor();
              final columns = fitted.clamp(2, maxColumns);

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 0.68,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final favorite = favorites[index];
                  return GameCard(
                    game: favorite.game,
                    stateOverride: GameUserState(
                      liked: favorite.liked,
                      completed: favorite.completed,
                    ),
                    onTap: () => _openGame(favorite),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  void _openGame(ProfileFavorite favorite) {
    final id = favorite.game.id;
    if (id == null || id.isEmpty) return;
    Get.toNamed(AppRoutes.gameDetails, arguments: {'gameId': id});
  }

  Widget _buildSkeleton(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.isMobile ? 3 : 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.68,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: cs.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 28,
            color: cs.onSurfaceVariant.withOpacity(0.4),
          ),
          const SizedBox(height: 8),
          Text(
            emptyLabel,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: cs.onSurfaceVariant.withOpacity(0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/values/app_colors.dart';
import '../../../data/models/game_model.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/game_card.dart';

/// Horizontal list of related games shown on the details page.
class SimilarGamesSection extends StatelessWidget {
  const SimilarGamesSection({super.key, required this.games, this.onSeeAll});

  final List<Game> games;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'ألعاب مشابهة أو ذات صلة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onSeeAll != null)
                TextButton(
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.detailsYellow,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'عرض المزيد',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 205,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: games.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final game = games[index];
              return SizedBox(
                width: 132,
                child: GameCard(
                  game: game,
                  showPrice: true,
                  showDealBadge: true,
                  onTap: () {
                    final id = game.id;
                    if (id == null || id.isEmpty) return;
                    // `preventDuplicates` must be disabled: this widget lives
                    // inside the game details page, so the target route is
                    // already the current one and GetX would silently skip
                    // the navigation (making the card look dead).
                    Get.toNamed(
                      AppRoutes.gameDetails,
                      arguments: {'gameId': id},
                      preventDuplicates: false,
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

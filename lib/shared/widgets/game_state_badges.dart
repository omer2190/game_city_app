import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../modules/games/controllers/game_membership_controller.dart';

/// Small membership chips rendered on top of a game poster.
///
/// Shows only the flags that are actually on:
/// - ❤️ red  → the user pressed «أحببت»
/// - 🔖 amber → the game is in «المفضلة»
/// - ✅ green → the user pressed «مكتملة»
///
/// Renders nothing when the user is signed out or the game has no flags, so it
/// is safe to drop on every card.
class GameStateBadges extends StatelessWidget {
  const GameStateBadges({
    super.key,
    required this.gameId,
    this.size = 18,
    this.spacing = 4,
    this.gap = 4,
  });

  /// Game whose flags are displayed.
  final String? gameId;

  /// Diameter of each chip.
  final double size;

  /// Space between chips.
  final double spacing;

  /// Minimum space reserved when the badges are empty.
  final double gap;

  static const _likedColor = Color(0xFFFF4D6A);
  static const _wishlistColor = Color(0xFFFFC542);
  static const _completedColor = Color(0xFF4ADE80);

  @override
  Widget build(BuildContext context) {
    if (gameId == null || gameId!.isEmpty) {
      return const SizedBox.shrink();
    }
    if (!Get.isRegistered<GameMembershipController>()) {
      return const SizedBox.shrink();
    }

    final controller = Get.find<GameMembershipController>();
    if (!controller.isLoggedIn) return const SizedBox.shrink();

    return Obx(() {
      final state = controller.stateOf(gameId);
      if (state.isEmpty) return SizedBox(height: size, width: gap);

      final chips = <Widget>[
        if (state.liked) _chip(Icons.favorite_rounded, _likedColor),
        if (state.inWishlist) _chip(Icons.bookmark_rounded, _wishlistColor),
        if (state.completed) _chip(Icons.check_rounded, _completedColor),
      ];

      return SizedBox(
        height: size,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < chips.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              chips[i],
            ],
          ],
        ),
      );
    });
  }

  Widget _chip(IconData icon, Color color) {
    return Container(
      width: size,
      height: size,
      // decoration: BoxDecoration(
      //   color: Colors.black.withOpacity(0.55),
      //   shape: BoxShape.circle,
      //   // border: Border.all(color: color.withOpacity(0.85), width: 1),
      // ),
      child: Icon(icon, size: size * 0.9, color: color),
    );
  }
}

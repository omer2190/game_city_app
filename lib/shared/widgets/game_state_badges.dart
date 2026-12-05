import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/game_model.dart';
import '../../modules/games/controllers/game_membership_controller.dart';

/// Small membership chips rendered on top of a game poster.
///
/// Exactly three lists exist, one chip per list:
/// - 🔖 amber → the game is in «قائمة الأمنيات»
/// - ❤️ red   → the game is in «المفضلة»
/// - ✅ green → the game is in «أكملتها»
///
/// Renders nothing when the user is signed out or the game has no flags, so it
/// is safe to drop on every card. The chips read a single source of truth
/// ([GameMembershipController]) so every page shows the same state.
class GameStateBadges extends StatelessWidget {
  const GameStateBadges({
    super.key,
    required this.gameId,
    this.size = 18,
    this.spacing = 4,
    this.gap = 4,
    this.state,
  });

  /// Game whose flags are displayed.
  final String? gameId;

  /// Diameter of each chip.
  final double size;

  /// Space between chips.
  final double spacing;

  /// Minimum width reserved when the badges are empty.
  final double gap;

  /// Explicit flags. When provided the chips are drawn from [state] without
  /// reading the [GameMembershipController], so it also works for another
  /// user's profile (visitor view) and in tests.
  final GameUserState? state;

  static const _likedColor = Color(0xFFFF4D6A);
  static const _wishlistColor = Color(0xFFFFC542);
  static const _completedColor = Color(0xFF4ADE80);
  @override
  Widget build(BuildContext context) {
    if (gameId == null || gameId!.isEmpty) {
      return const SizedBox.shrink();
    }

    final override = state;
    if (override != null) return _buildChips(context, override);

    if (!Get.isRegistered<GameMembershipController>()) {
      return const SizedBox.shrink();
    }

    final controller = Get.find<GameMembershipController>();
    if (!controller.isLoggedIn) return const SizedBox.shrink();

    return Obx(() => _buildChips(context, controller.stateOf(gameId)));
  }

  Widget _buildChips(BuildContext context, GameUserState flags) {
    // No height on purpose: callers place the row at a poster corner, and a
    // fixed height would also reserve space when every flag is off.
    if (flags.isEmpty) return SizedBox(width: gap);

    final chips = <Widget>[
      if (flags.inWishlist)
        _chip(Icons.bookmark_rounded, _wishlistColor, 'في قائمة الأمنيات'),
      if (flags.liked) _chip(Icons.favorite, _likedColor, 'في المفضلة'),
      if (flags.inPlayNow)
        _chip(Icons.check_circle_rounded, _completedColor, 'أكملتها'),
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
  }

  Widget _chip(IconData icon, Color color, String label) {
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.9, color: color),
        ),
      ),
    );
  }
}

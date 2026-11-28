import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../shared/widgets/game_state_badges.dart';
import '../../games/controllers/game_membership_controller.dart';

/// Poster game card used by the home dashboard shelves.
///
/// Matches the dashboard design: a 2:3 poster with a dark bottom scrim,
/// a discount / free badge, a wishlist toggle, the rating and the price.
class GamePosterCard extends StatelessWidget {
  const GamePosterCard({
    super.key,
    required this.game,
    this.onTap,
    this.showWishlistButton = true,
  });

  final Game game;
  final VoidCallback? onTap;

  /// Hides the wishlist toggle (e.g. when the controller is not available).
  final bool showWishlistButton;

  static const Color _ratingColor = Color(0xFFFFC542);
  static const Color _priceColor = Color(0xFF4ADE80);
  static const Color _discountColor = Color(0xFFB3283F);
  static const Color _freeColor = Color(0xFF2E9E5B);
  static const Color _soonColor = Color(0xFFD97706);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: game.title ?? 'لعبة',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildCover(context),

              // Bottom scrim so the rating and price stay readable.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 88,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.92),
                          Colors.black.withOpacity(0.45),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ),
              ),

              // Badge (discount / free / coming soon)
              if (_badgeLabel != null)
                PositionedDirectional(top: 6, start: 6, child: _buildBadge()),

              // Wishlist toggle
              if (showWishlistButton && game.id != null)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: _buildWishlistButton(context),
                ),

              // Membership badges (liked / wishlist / completed)
              if (game.id != null)
                PositionedDirectional(
                  start: 6,
                  bottom: 30,
                  child: GameStateBadges(gameId: game.id, size: 18),
                ),

              // Rating (left) + price (right)
              PositionedDirectional(
                start: 6,
                end: 6,
                bottom: 5,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: _buildPrice()),
                    const SizedBox(width: 4),
                    _buildRating(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Cover ───────────────────────────────────────────────────────────────

  Widget _buildCover(BuildContext context) {
    final image = game.image;
    if (image == null || image.trim().isEmpty) {
      return _buildCoverFallback(context);
    }

    return CachedNetworkImage(
      imageUrl: image,
      fit: BoxFit.cover,
      placeholder: (_, __) => _buildCoverFallback(context, showTitle: false),
      errorWidget: (_, __, ___) =>
          _buildCoverFallback(context, showTitle: true),
    );
  }

  Widget _buildCoverFallback(BuildContext context, {bool showTitle = true}) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withOpacity(0.35),
            colorScheme.secondary,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Center(
          child: showTitle
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sports_esports_rounded,
                      size: 26,
                      color: Colors.white.withOpacity(0.35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      game.title ?? '',
                      maxLines: 3,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                )
              : Icon(
                  Icons.sports_esports_rounded,
                  size: 26,
                  color: Colors.white.withOpacity(0.2),
                ),
        ),
      ),
    );
  }

  // ── Badge ───────────────────────────────────────────────────────────────

  String? get _badgeLabel {
    if (game.isFreeGame) return 'مجاني';
    final cut = game.discountPercent;
    if (cut != null && cut > 0) return 'خصم $cut%';
    if (game.status == 'coming_soon') return 'قريباً';
    return null;
  }

  Color get _badgeColor {
    if (game.isFreeGame) return _freeColor;
    if ((game.discountPercent ?? 0) > 0) return _discountColor;
    return _soonColor;
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: _badgeColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _badgeLabel!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }

  // ── Wishlist toggle ─────────────────────────────────────────────────────

  Widget _buildWishlistButton(BuildContext context) {
    if (!Get.isRegistered<GameMembershipController>()) {
      return const SizedBox.shrink();
    }

    final controller = Get.find<GameMembershipController>();
    if (!controller.isLoggedIn) return const SizedBox.shrink();

    final gameId = game.id!;

    return Obx(() {
      final saved = controller.stateOf(gameId).inWishlist;

      return GestureDetector(
        onTap: () => controller.toggleWishlist(game),
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: saved ? _freeColor : Colors.black.withOpacity(0.38),
            border: Border.all(color: Colors.white24, width: 0.6),
          ),
          child: Icon(
            saved ? Icons.check_rounded : Icons.bookmark_border_rounded,
            size: 13,
            color: Colors.white,
          ),
        ),
      );
    });
  }

  // ── Rating & price ──────────────────────────────────────────────────────

  Widget _buildRating() {
    final rating = game.rating ?? game.internalRating;
    if (rating == null || rating <= 0) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 11, color: _ratingColor),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildPrice() {
    final current = game.displayPrice;
    if (current == null || current.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final original = game.displayOriginalPrice;
    final showOriginal =
        game.hasDiscount &&
        original != null &&
        original.trim().isNotEmpty &&
        original != current;

    final priceColor = (game.isFreeGame || game.hasDiscount)
        ? _priceColor
        : Colors.white70;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showOriginal)
          Text(
            original,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 7,
              height: 1.2,
              decoration: TextDecoration.lineThrough,
              decorationColor: Colors.white.withOpacity(0.55),
            ),
          ),
        Text(
          current,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: priceColor,
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

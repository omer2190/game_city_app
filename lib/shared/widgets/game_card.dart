import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_colors.dart';
import 'game_state_badges.dart';
import '../../data/models/game_model.dart';

class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    this.onTap,
    this.title,
    this.image,
    this.platforms,
    this.worth,
    this.price,
    this.id,
    this.game,
    this.showW = false,
  });

  final VoidCallback? onTap;
  final String? title;
  final String? image;
  final List<String>? platforms;
  final String? worth;
  final String? price;
  final String? id;
  final Game? game;
  final bool showW;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  var _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final displayImage = game?.image ?? widget.image;
    final displayId = game?.id ?? widget.id;

    final isDesktop = MediaQuery.of(context).size.width > 600;

    return MouseRegion(
      onEnter: isDesktop ? (_) => setState(() => _isHovered = true) : null,
      onExit: isDesktop ? (_) => setState(() => _isHovered = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: _isHovered
            ? Matrix4.translationValues(0, -4, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
        child: Material(
          borderRadius: BorderRadius.circular(8),
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Image
                if (displayImage != null)
                  CachedNetworkImage(
                    imageUrl: displayImage,
                    imageBuilder: (context, imageProvider) => Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          child: Image(image: imageProvider, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                    placeholder: (context, url) => Container(
                      color: Colors.grey[900],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[900],
                      child: const Icon(Icons.error, color: Colors.red),
                    ),
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                  ),

                // ── Membership badges (liked / wishlist / completed) ──
                if (displayId != null)
                  Positioned(
                    top: 0,
                    left: 6,
                    child: GameStateBadges(gameId: displayId, size: 20),
                  ),

                Positioned(
                  bottom: 0,
                  // right: 6,
                  child: ClipPath(
                    child: Container(
                      height: 100,
                      width: 200,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: getColor(game!),
                            blurRadius: 60,
                            offset: Offset(70, 70),
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // تقييم اللعبة
                if (widget.game?.rating != null)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    // right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.secondary.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Row(
                        children: [
                          Text(
                            widget.game?.rating?.toStringAsFixed(1) ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.star,
                            size: 10,
                            color: Colors.yellowAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color getColor(Game game) {
    if (game.hasDiscount && widget.showW) {
      return AppColors.primaryDark;
    }
    if (game.isFreeLimited && widget.showW) {
      return AppColors.error;
    }
    return Colors.transparent;
  }
}

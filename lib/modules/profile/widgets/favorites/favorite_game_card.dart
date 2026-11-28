import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../data/models/profile_favorite_model.dart';

/// Portrait poster tile for the favorites grid, with liked / completed badges
/// and the game rating at the bottom.
class FavoriteGameCard extends StatelessWidget {
  const FavoriteGameCard({super.key, required this.favorite, this.onTap});

  final ProfileFavorite favorite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final game = favorite.game;
    final rating = game.internalRating ?? game.rating;

    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 0.68,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPoster(game.image, cs),
              // Readability gradient for the badges.
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.35),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                    stops: const [0.0, 0.28, 0.62, 1.0],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 5,
                start: 5,
                child: Row(
                  children: [
                    if (favorite.liked)
                      _badge(Icons.favorite, Colors.redAccent),
                    if (favorite.liked && favorite.completed)
                      const SizedBox(width: 4),
                    if (favorite.completed)
                      _badge(Icons.check, cs.primary, filled: true),
                  ],
                ),
              ),
              PositionedDirectional(
                bottom: 5,
                start: 5,
                end: 5,
                child: Row(
                  children: [
                    if (rating != null) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 11,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (game.platforms != null && game.platforms!.isNotEmpty)
                      Icon(
                        Icons.desktop_windows_rounded,
                        size: 11,
                        color: Colors.white.withOpacity(0.75),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(IconData icon, Color color, {bool filled = false}) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: filled ? color : Colors.black.withOpacity(0.45),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 11, color: filled ? Colors.black : color),
    );
  }

  Widget _buildPoster(String? image, ColorScheme cs) {
    if (image == null || image.isEmpty) return _placeholder(cs);
    return CachedNetworkImage(
      imageUrl: image,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 300),
      placeholder: (_, __) => _placeholder(cs),
      errorWidget: (_, __, ___) => _placeholder(cs),
    );
  }

  Widget _placeholder(ColorScheme cs) {
    return Container(
      color: cs.secondary.withOpacity(0.5),
      child: Icon(
        Icons.videogame_asset_rounded,
        size: 28,
        color: Colors.white.withOpacity(0.25),
      ),
    );
  }
}

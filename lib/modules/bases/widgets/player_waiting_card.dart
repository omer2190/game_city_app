import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/models/home_dashboard_model.dart';
import '../../../shared/widgets/safe_cached_avatar.dart';

/// A player who shares at least one `playNow` game with the current user.
///
/// Matches the dashboard design: the shared game's cover fills the poster and
/// the player's avatar, name and username sit over a dark bottom gradient.
class PlayerWaitingCard extends StatelessWidget {
  const PlayerWaitingCard({super.key, required this.entry, this.onTap});

  final MatchmakerUser entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: _displayName(),
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildCover(context),

              // Bottom scrim for the player identity.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 96,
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

              Positioned(
                left: 8,
                right: 8,
                bottom: 8,
                child: Row(
                  children: [
                    SafeCachedAvatar(
                      user: entry.user?.toUserModel(),
                      radius: 14,
                      showLevelFrame: false,
                      borderWidth: 1.4,
                      borderColor: Colors.white70,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _displayName(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          if (_userName().isNotEmpty)
                            Text(
                              '@${_userName()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.62),
                                fontSize: 8.5,
                                height: 1.3,
                              ),
                            ),
                        ],
                      ),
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

  // ── Cover ───────────────────────────────────────────────────────────────

  Widget _buildCover(BuildContext context) {
    final imageUrl = entry.game?.image;
    if (imageUrl == null || imageUrl.trim().isEmpty) {
      return _buildCoverFallback(context);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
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
                      _gameTitle(),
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

  // ── Helpers ─────────────────────────────────────────────────────────────

  String _gameTitle() {
    final title = entry.game?.title?.trim() ?? '';
    return title.isEmpty ? 'لعبة مشتركة' : title;
  }

  String _displayName() {
    final fullName = entry.user?.fullName.trim() ?? '';
    if (fullName.isNotEmpty) return fullName;

    final userName = entry.user?.userName?.trim() ?? '';
    if (userName.isNotEmpty) return userName;

    return 'لاعب';
  }

  String _userName() => entry.user?.userName?.trim() ?? '';
}

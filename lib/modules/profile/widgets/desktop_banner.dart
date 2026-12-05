import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/models/profile_stats_model.dart';
import 'hero/profile_identity_block.dart';
import 'hero/profile_stats_row.dart';
import 'hero/profile_xp_bar.dart';
import 'profile_default_cover.dart';

/// Wide profile header used inside the desktop dialog.
///
/// Same visual language as the mobile hero but the identity sits beside the
/// avatar and the XP bar / counters share a row underneath.
class DesktopBanner extends StatelessWidget {
  const DesktopBanner({
    super.key,
    required this.avatar,
    required this.name,
    required this.userName,
    this.bio,
    this.isVerified = false,
    this.level,
    this.rankLabel,
    this.stats,
    this.coverUrl,
    this.actions,
    this.friendsCount,
    this.onFriendsTap,
    this.quickActions = const [],
    this.trailing,
    this.bottom,
    this.height = 350,
  });

  final Widget avatar;
  final String name;
  final String userName;
  final String? bio;
  final bool isVerified;
  final int? level;
  final String? rankLabel;
  final ProfileStats? stats;
  final String? coverUrl;
  final Widget? actions;
  final int? friendsCount;
  final VoidCallback? onFriendsTap;
  final List<Widget> quickActions;
  final Widget? trailing;
  final Widget? bottom;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final progress = stats?.xpProgress;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildCover(cs),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.28),
                    Colors.transparent,
                    cs.secondary.withOpacity(0.9),
                    cs.secondary,
                    theme.scaffoldBackgroundColor,
                  ],
                  stops: const [0.0, 0.18, 0.5, 0.88, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.45), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: 0,
            bottom: 14,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileIdentityBlock(
                    layout: ProfileIdentityLayout.inline,
                    avatar: avatar,
                    name: name,
                    userName: userName,
                    bio: bio,
                    isVerified: isVerified,
                    level: level,
                    rankLabel: rankLabel,
                    friendsCount: friendsCount,
                    onFriendsTap: onFriendsTap,
                    quickActions: quickActions,
                    trailing: trailing,
                  ),
                  if (progress != null && progress.isRenderable) ...[
                    const SizedBox(height: 14),
                    ProfileXpBar(progress: progress),
                  ],
                  if (stats != null && stats!.hasStats) ...[
                    const SizedBox(height: 10),
                    ProfileStatsRow(
                      messagesCount: stats!.messagesCount,
                      playHours: stats!.playHours,
                    ),
                  ],
                  if (bottom != null) ...[const SizedBox(height: 10), bottom!],
                ],
              ),
            ),
          ),
          // Last so the glass buttons paint and hit-test above the identity
          // content (same reason as in ProfileHeroHeader).
          if (actions != null)
            Positioned(top: 12, left: 16, right: 16, child: actions!),
        ],
      ),
    );
  }

  Widget _buildCover(ColorScheme cs) {
    final url = coverUrl;
    if (url == null || url.trim().isEmpty) return _placeholder(cs);

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 400),
      placeholder: (_, __) => _placeholder(cs),
      errorWidget: (_, __, ___) => _placeholder(cs),
    );
  }

  Widget _placeholder(ColorScheme cs) {
    // No cover (or it failed to load): show the branded default instead of an
    // empty gradient.
    return const ProfileDefaultCover(
      alignment: Alignment(0, -0.35),
      logoSize: 84,
    );
  }
}

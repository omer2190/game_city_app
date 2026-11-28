import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../data/models/profile_stats_model.dart';
import '../profile_default_cover.dart';
import 'profile_identity_block.dart';
import 'profile_stats_row.dart';
import 'profile_xp_bar.dart';

/// Collapsing profile header: cover image, glass action bar, avatar, identity,
/// XP bar and the two counters.
///
/// The identity area is bottom-anchored and clipped while the header collapses,
/// so nothing overflows once the toolbar height is reached.
class ProfileHeroHeader extends StatelessWidget {
  const ProfileHeroHeader({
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
    this.friendsLabel = 'الأصدقاء',
    this.friendCountLabel = 'صديق',
    this.quickActions = const [],
    this.trailing,
    this.bottom,
    this.expandedHeight = 470,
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

  /// Glass action row rendered on the cover (back / edit / share / more).
  final Widget? actions;

  final int? friendsCount;
  final VoidCallback? onFriendsTap;
  final String friendsLabel;
  final String friendCountLabel;
  final List<Widget> quickActions;

  /// Overrides the friends shortcut (visitor actions).
  final Widget? trailing;

  /// Extra content under the counters (e.g. friend / message / block buttons).
  final Widget? bottom;

  final double expandedHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final topInset = MediaQuery.of(context).padding.top;
    final progress = stats?.xpProgress;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      collapsedHeight: kToolbarHeight + topInset,
      pinned: true,
      stretch: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: cs.secondary,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: null,
      actions: const [],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: LayoutBuilder(
          builder: (context, constraints) {
            // 1 → fully expanded, 0 → collapsed to the toolbar height.
            final collapsed = kToolbarHeight + topInset;
            final span = expandedHeight - collapsed;
            final ratio = span <= 0
                ? 1.0
                : ((constraints.maxHeight - collapsed) / span).clamp(0.0, 1.0);

            return Stack(
              // fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                _buildCover(cs),
                // Cover → theme fade.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.30),
                          Colors.transparent,
                          cs.secondary.withOpacity(0.88),
                          cs.secondary,
                          theme.scaffoldBackgroundColor,
                        ],
                        stops: const [0.0, 0.16, 0.44, 0.82, 1.0],
                      ),
                    ),
                  ),
                ),
                // Top scrim keeps the glass buttons readable.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: topInset + 96,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                if (actions != null)
                  Positioned(
                    top: topInset + 6,
                    left: 12,
                    right: 12,
                    child: actions!,
                  ),
                // Bounded by `top` + `bottom` so the content never receives an
                // unbounded height (which would break layout while collapsing).
                Positioned(
                  left: 16,
                  right: 16,
                  top: 0,
                  bottom: 8,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Opacity(
                      opacity: ratio,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileIdentityBlock(
                            avatar: avatar,
                            name: name,
                            userName: userName,
                            bio: bio,
                            isVerified: isVerified,
                            level: level,
                            rankLabel: rankLabel,
                            friendsCount: friendsCount,
                            onFriendsTap: onFriendsTap,
                            friendsLabel: friendsLabel,
                            friendCountLabel: friendCountLabel,
                            quickActions: quickActions,
                            trailing: trailing,
                          ),
                          if (progress != null && progress.isRenderable) ...[
                            const SizedBox(height: 10),
                            ProfileXpBar(progress: progress),
                          ],
                          if (stats != null && stats!.hasStats) ...[
                            const SizedBox(height: 12),
                            ProfileStatsRow(
                              messagesCount: stats!.messagesCount,
                              playHours: stats!.playHours,
                            ),
                          ],
                          if (bottom != null) ...[
                            const SizedBox(height: 10),
                            bottom!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCover(ColorScheme cs) {
    final url = coverUrl;
    if (url == null || url.trim().isEmpty) return _buildPlaceholder(cs);

    return SizedBox(
      // height: 100,
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        height: 300,
        fadeInDuration: const Duration(milliseconds: 400),
        placeholder: (_, __) => _buildPlaceholder(cs),
        errorWidget: (_, __, ___) => _buildPlaceholder(cs),
      ),
    );
  }

  Widget _buildPlaceholder(ColorScheme cs) {
    // No cover (or it failed to load): show the branded default instead of an
    // empty gradient.
    return const ProfileDefaultCover();
  }
}

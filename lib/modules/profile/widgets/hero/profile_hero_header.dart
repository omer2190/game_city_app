import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../data/models/profile_stats_model.dart';
import '../profile_default_cover.dart';
import 'profile_bio_card.dart';
import 'profile_cover_palette.dart';
import 'profile_identity_block.dart';
import 'profile_stats_row.dart';
import 'profile_xp_bar.dart';

/// Collapsing profile header: cover image, glass action bar, avatar, identity,
/// bio card, XP bar and the two counters.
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
    this.onBioEdit,
    this.expandedHeight = 580,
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

  /// Opens the bio editor; owners only. Also enables the empty "add a bio"
  /// call to action.
  final VoidCallback? onBioEdit;

  final double expandedHeight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // The cover's dominant colour tints the whole header; the theme accent is
    // used while it is being extracted and when there is no cover at all.
    return _CoverAccentBuilder(
      coverUrl: coverUrl,
      fallback: cs.secondary,
      builder: _buildAppBar,
    );
  }

  Widget _buildAppBar(BuildContext context, Color accent) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final topInset = MediaQuery.of(context).padding.top;
    final progress = stats?.xpProgress;
    final hasBio = bio != null && bio!.trim().isNotEmpty;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      collapsedHeight: kToolbarHeight + topInset,
      pinned: true,
      stretch: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: theme.scaffoldBackgroundColor,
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

            // Cover height is capped by the current header height, so the
            // column never overflows while the app bar collapses.
            final coverHeight = math.min(250.0, constraints.maxHeight);

            return Stack(
              // fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,
              children: [
                SizedBox(
                  child: Column(
                    children: [
                      _buildCover(cs, coverHeight),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                accent,
                                theme.scaffoldBackgroundColor,
                                // theme.scaffoldBackgroundColor,
                              ],
                              stops: [0.0, 0.5],
                            ),
                          ),
                        ),
                      ),
                    ],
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
                  bottom: 30,
                  // Reversed + non-scrollable keeps the content bottom-anchored
                  // and clips it instead of overflowing when an expanded bio
                  // (or a very short viewport) makes it taller than the header.
                  child: SingleChildScrollView(
                    reverse: true,
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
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
                            showBio: false,
                            isVerified: isVerified,
                            level: level,
                            rankLabel: rankLabel,
                            friendsCount: friendsCount,
                            onFriendsTap: onFriendsTap,
                            friendsLabel: friendsLabel,
                            friendCountLabel: friendCountLabel,
                            // quickActions: quickActions,
                            trailing: trailing,
                          ),
                          if (hasBio || onBioEdit != null) ...[
                            const SizedBox(height: 10),
                            ProfileBioCard(bio: bio, onEdit: onBioEdit),
                          ],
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

  Widget _buildCover(ColorScheme cs, double height) {
    final url = coverUrl;
    final Widget content = url == null || url.trim().isEmpty
        ? _buildPlaceholder(cs)
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.fill,
            fadeInDuration: const Duration(milliseconds: 400),
            placeholder: (_, __) => _buildPlaceholder(cs),
            errorWidget: (_, __, ___) => _buildPlaceholder(cs),
          );

    return SizedBox(height: height, child: content);
  }

  Widget _buildPlaceholder(ColorScheme cs) {
    // No cover (or it failed to load): show the branded default instead of an
    // empty gradient.
    return const ProfileDefaultCover();
  }
}

/// Resolves the cover's dominant colour once per cover URL and rebuilds the
/// app bar with it. Falls back to [fallback] when there is no cover or it
/// could not be read.
class _CoverAccentBuilder extends StatefulWidget {
  const _CoverAccentBuilder({
    required this.coverUrl,
    required this.fallback,
    required this.builder,
  });

  final String? coverUrl;
  final Color fallback;
  final Widget Function(BuildContext context, Color accent) builder;

  @override
  State<_CoverAccentBuilder> createState() => _CoverAccentBuilderState();
}

class _CoverAccentBuilderState extends State<_CoverAccentBuilder> {
  Color? _accent;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _CoverAccentBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.coverUrl != widget.coverUrl) _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    final url = widget.coverUrl?.trim();

    if (url == null || url.isEmpty) {
      // A build always follows initState / didUpdateWidget, so no setState is
      // needed to drop the previous cover's colour.
      _accent = null;
      return;
    }

    final accent = await ProfileCoverPalette.fromUrl(url);
    if (!mounted || requestId != _requestId) return;
    setState(() => _accent = accent);
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _accent ?? widget.fallback);
}

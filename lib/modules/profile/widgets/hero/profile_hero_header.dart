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
/// The avatar is always centred on the cover's bottom edge: the cover is sized
/// from the height of everything below it, so the alignment holds with or
/// without a bio and as the counters grow. While the header collapses the
/// identity fades out and is clipped instead of overflowing.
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
    this.avatarRadius = 44,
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

  /// Half the height of [avatar]. The cover is cut exactly at this distance
  /// from the identity's top, which puts the avatar's centre on its edge.
  final double avatarRadius;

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

            return ClipRect(
              child: CustomMultiChildLayout(
                delegate: _HeroBackgroundLayout(
                  topInset: topInset,
                  avatarRadius: avatarRadius,
                  maxCoverHeight: _kMaxCoverHeight,
                ),
                children: [
                  // Painted back to front.
                  LayoutId(
                    id: _HeroSlot.gradient,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [accent, theme.scaffoldBackgroundColor],
                          stops: const [0.0, 0.5],
                        ),
                      ),
                    ),
                  ),
                  LayoutId(id: _HeroSlot.cover, child: _buildCover(cs)),

                  // Top scrim keeps the glass buttons readable.
                  LayoutId(
                    id: _HeroSlot.scrim,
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

                  // Declared before the action row so the glass buttons paint
                  // and hit-test above it: the content contains a scrollable
                  // bio card whose gesture detector is opaque.
                  LayoutId(
                    id: _HeroSlot.identity,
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

                  if (actions != null)
                    LayoutId(id: _HeroSlot.actions, child: actions!),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCover(ColorScheme cs) {
    final url = coverUrl;
    return url == null || url.trim().isEmpty
        ? _buildPlaceholder(cs)
        : CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.fill,
            fadeInDuration: const Duration(milliseconds: 400),
            placeholder: (_, __) => _buildPlaceholder(cs),
            errorWidget: (_, __, ___) => _buildPlaceholder(cs),
          );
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

/// Maximum cover height in the expanded header.
const double _kMaxCoverHeight = 250;

/// Children of the hero background, painted in declaration order.
enum _HeroSlot { gradient, cover, scrim, identity, actions }

/// Positions the hero layers so that the avatar's centre always sits on the
/// cover's bottom edge.
///
/// The identity content is measured first: its height decides the cover
/// height, so a profile with a long bio, a full counter row or extra bottom
/// actions simply gets a shorter cover instead of pushing the avatar off the
/// edge or clipping the content. While the header collapses the available
/// height shrinks, which keeps the avatar on the (shrinking) cover edge.
class _HeroBackgroundLayout extends MultiChildLayoutDelegate {
  _HeroBackgroundLayout({
    required this.topInset,
    required this.avatarRadius,
    required this.maxCoverHeight,
  });

  final double topInset;
  final double avatarRadius;
  final double maxCoverHeight;

  static const double _horizontalPadding = 16;
  static const double _actionsInset = 12;
  static const double _bottomPadding = 24;

  @override
  void performLayout(Size size) {
    final width = size.width;
    final height = size.height;
    final contentWidth = math.max(0.0, width - _horizontalPadding * 2);

    // Measure the identity block first: the cover height depends on it.
    final identitySize = layoutChild(
      _HeroSlot.identity,
      BoxConstraints(maxWidth: contentWidth),
    );

    // The cover ends where the avatar is centred. Shrink it when the content
    // below does not fit, so nothing is cut off at the bottom.
    final allowedCenter =
        height - _bottomPadding - identitySize.height + avatarRadius;
    final maxCenter = math.min(maxCoverHeight, height);
    final minCenter = math.min(avatarRadius, maxCenter);
    final avatarCenterY = allowedCenter.clamp(minCenter, maxCenter);

    layoutChild(
      _HeroSlot.cover,
      BoxConstraints.tightFor(width: width, height: avatarCenterY),
    );
    positionChild(_HeroSlot.cover, Offset.zero);

    final gradientHeight = math.max(0.0, height - avatarCenterY);
    layoutChild(
      _HeroSlot.gradient,
      BoxConstraints.tightFor(width: width, height: gradientHeight),
    );
    positionChild(_HeroSlot.gradient, Offset(0, avatarCenterY));

    final scrimHeight = math.min(height, topInset + 96);
    layoutChild(
      _HeroSlot.scrim,
      BoxConstraints.tightFor(width: width, height: scrimHeight),
    );
    positionChild(_HeroSlot.scrim, Offset.zero);

    positionChild(
      _HeroSlot.identity,
      Offset(_horizontalPadding, avatarCenterY - avatarRadius),
    );

    if (hasChild(_HeroSlot.actions)) {
      final actionsSize = layoutChild(
        _HeroSlot.actions,
        BoxConstraints(maxWidth: math.max(0.0, width - _actionsInset * 2)),
      );
      // Keep the row reachable while the header collapses.
      final actionsTop = (topInset + 6)
          .clamp(0.0, math.max(0.0, height - actionsSize.height))
          .toDouble();
      positionChild(_HeroSlot.actions, Offset(_actionsInset, actionsTop));
    }
  }

  @override
  bool shouldRelayout(covariant _HeroBackgroundLayout oldDelegate) =>
      topInset != oldDelegate.topInset ||
      avatarRadius != oldDelegate.avatarRadius ||
      maxCoverHeight != oldDelegate.maxCoverHeight;
}

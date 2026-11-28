import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/values/level_assets.dart';
import '../../data/models/user_model.dart';

class SafeCachedAvatar extends StatelessWidget {
  const SafeCachedAvatar({
    super.key,
    required this.user,
    this.radius = 22,
    this.borderColor,
    this.borderWidth = 0,
    this.backgroundColor,
    this.onTap,
    this.showLevelFrame = true,
    this.minFrameRadius = _minFrameRadius,
  });

  /// The user whose avatar is displayed.
  ///
  /// May be `null` (e.g. a guest or before the profile finishes loading);
  /// a generic person icon is shown in that case.
  final UserModel? user;

  /// Avatar radius in logical pixels.
  final double radius;

  final Color? borderColor;
  final double borderWidth;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  /// Whether to overlay the user's level frame on the avatar.
  ///
  /// The frame is only rendered when the avatar is large enough to show it
  /// meaningfully (radius >= [minFrameRadius]) and the user has a known level.
  final bool showLevelFrame;

  /// Minimum avatar radius for which the level frame is rendered.
  ///
  /// Pass a smaller value (e.g. `0`) to show the frame on avatars that are
  /// too small for the default threshold.
  final double minFrameRadius;

  /// Default minimum avatar radius for which the level frame is rendered.
  static const double _minFrameRadius = 24;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBorderColor =
        borderColor ?? theme.colorScheme.primary.withAlpha(50);
    final effectiveBgColor = backgroundColor ?? theme.colorScheme.secondary;

    final level = showLevelFrame && radius >= minFrameRadius && user != null
        ? LevelAssets.levelOf(user!)
        : null;
    final geometry = level != null ? LevelAssets.geometryFor(level) : null;
    final frameAsset = level != null ? LevelAssets.frameAssetFor(level) : null;

    Widget avatar;
    if (geometry != null && frameAsset != null) {
      avatar = _buildFramedAvatar(
        theme,
        effectiveBgColor,
        geometry,
        frameAsset,
      );
    } else {
      avatar = SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: ClipOval(
          child: _buildPhoto(theme, effectiveBgColor, radius * 2, radius * 2),
        ),
      );
    }

    // Optional border (skipped when the level frame is shown).
    if (borderWidth > 0 && geometry == null) {
      avatar = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: effectiveBorderColor, width: borderWidth),
        ),
        child: avatar,
      );
    }

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }

    return avatar;
  }

  /// Avatar with the level frame overlaid on top.
  ///
  /// The photo is clipped to the exact shape of the frame hole and the frame
  /// image is positioned so its hole aligns with the avatar center. The frame
  /// extends beyond the avatar bounds (decorative border).
  Widget _buildFramedAvatar(
    ThemeData theme,
    Color bgColor,
    LevelFrameGeometry geometry,
    String frameAsset,
  ) {
    // Scale the frame so the hole height matches the avatar diameter.
    final scale = (radius * 2) / geometry.holeH;

    // Slight overscan so the photo always covers the hole edge (no gaps).
    const overscan = 1.03;
    final boxW = geometry.maxHalfWidth * geometry.holeH * scale * overscan;
    final boxH = geometry.holeH * scale * overscan;

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Avatar photo clipped to the frame hole shape.
          Positioned(
            left: radius - boxW / 2,
            top: radius - boxH / 2,
            child: ClipPath(
              clipper: LevelHoleClipper(geometry.holePts),
              child: SizedBox(
                width: boxW,
                height: boxH,
                child: _buildPhoto(theme, bgColor, boxW, boxH),
              ),
            ),
          ),
          // Frame overlay.
          Positioned(
            left: radius - geometry.holeCx * scale,
            top: radius - geometry.holeCy * scale + 1,
            child: Image.asset(
              frameAsset,
              width: geometry.imgW * scale,
              height: geometry.imgH * scale,
              fit: BoxFit.fill,
            ),
          ),
        ],
      ),
    );
  }

  /// The photo (or fallback) filling a box of the given size.
  Widget _buildPhoto(ThemeData theme, Color bgColor, double w, double h) {
    final imageUrl = _firstImageUrl;
    if (imageUrl != null) {
      return SizedBox(
        width: w,
        height: h,
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) =>
                _buildFallbackBox(theme, bgColor, w, h),
            placeholder: (_, __) => _buildFallbackBox(theme, bgColor, w, h),
            imageBuilder: (_, p) => Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: p,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withOpacity(0.3),
                    BlendMode.darken,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return _buildFallbackBox(theme, bgColor, w, h);
  }

  /// First non-empty image URL, or `null` when the user has no picture.
  String? get _firstImageUrl {
    final images = user?.userImage;
    if (images == null || images.isEmpty) return null;
    for (final url in images) {
      final trimmed = url.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  /// Themed circle used while the photo loads and when there is no photo.
  Widget _buildFallbackBox(ThemeData theme, Color bgColor, double w, double h) {
    final highlight =
        Color.lerp(bgColor, theme.colorScheme.primary, 0.35) ?? bgColor;

    return SizedBox(
      width: w,
      height: h,
      child: ClipOval(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [highlight, bgColor],
            ),
          ),
          child: Center(child: _buildFallback(theme, h)),
        ),
      ),
    );
  }

  Widget _buildFallback(ThemeData theme, double size) {
    final initials = _initials;

    if (initials != null) {
      return Text(
        initials,
        maxLines: 1,
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          height: 1.1,
        ),
      );
    }

    // No name at all (guest / incomplete profile): generic player icon.
    return Icon(
      Icons.sports_esports_rounded,
      color: theme.colorScheme.primary,
      size: size * 0.5,
    );
  }

  /// `ح` + `ب` from first/last name, falling back to the username.
  String? get _initials {
    String? firstLetter(String? value) {
      final trimmed = value?.trim();
      if (trimmed == null || trimmed.isEmpty) return null;
      // Take the first rune so surrogate pairs (emoji) stay intact.
      return String.fromCharCode(trimmed.runes.first).toUpperCase();
    }

    final first = firstLetter(user?.firstName);
    final last = firstLetter(user?.lastName);
    if (first != null && last != null) return '$first$last';
    if (first != null) return first;

    return firstLetter(user?.userName);
  }
}

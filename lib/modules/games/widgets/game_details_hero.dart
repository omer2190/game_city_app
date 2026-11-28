import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/values/app_colors.dart';
import '../../../data/models/game_model.dart';

/// Full-bleed media carousel used at the top of the game details page.
///
/// Shows the cover art followed by the available screenshots, with page
/// arrows, dot indicators and an overlay button for the game trailer.
class GameDetailsHero extends StatefulWidget {
  const GameDetailsHero({
    super.key,
    required this.game,
    this.onWatchTrailer,
    this.rounded = false,
  });

  final Game game;
  final VoidCallback? onWatchTrailer;

  /// Rounds the corners (used on tablet/desktop where the hero is not
  /// flush with the screen edges).
  final bool rounded;

  @override
  State<GameDetailsHero> createState() => _GameDetailsHeroState();
}

class _GameDetailsHeroState extends State<GameDetailsHero> {
  late final PageController _controller = PageController();
  late final List<String> _images = _collectImages();
  int _current = 0;

  List<String> _collectImages() {
    final seen = <String>{};
    final images = <String>[];

    void add(String? url) {
      final value = url?.trim();
      if (value != null && value.isNotEmpty && seen.add(value)) {
        images.add(value);
      }
    }

    add(widget.game.image);
    for (final screenshot in widget.game.screenshots ?? const <String>[]) {
      add(screenshot);
    }
    return images;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int delta) {
    if (_images.length < 2) return;
    final target = (_current + delta).clamp(0, _images.length - 1);
    if (target == _current) return;
    _controller.animateToPage(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final height = screenWidth < 600
        ? math.min(screenWidth * 0.65, 360.0)
        : 420.0;

    return ClipRRect(
      borderRadius: widget.rounded
          ? BorderRadius.circular(20)
          : BorderRadius.zero,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_images.isEmpty)
              _buildPlaceholder()
            else
              PageView.builder(
                controller: _controller,
                itemCount: _images.length,
                onPageChanged: (index) => setState(() => _current = index),
                itemBuilder: (context, index) => CachedNetworkImage(
                  imageUrl: _images[index],
                  fit: BoxFit.fill,
                  placeholder: (_, __) => Container(
                    color: AppColors.detailsSurface,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (_, __, ___) => _buildPlaceholder(),
                ),
              ),

            // Bottom fade so the image blends into the page background.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 130,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.backgroundDark.withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_images.length > 1) ...[
              Positioned(
                left: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildArrow(
                    Icons.chevron_left_rounded,
                    () => _goTo(
                      Directionality.of(context) == TextDirection.rtl ? 1 : -1,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _buildArrow(
                    Icons.chevron_right_rounded,
                    () => _goTo(
                      Directionality.of(context) == TextDirection.rtl ? -1 : 1,
                    ),
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 10, child: _buildDots()),
            ],

            if (widget.onWatchTrailer != null)
              Positioned(right: 12, bottom: 26, child: _buildTrailerButton()),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.detailsSurface,
      child: const Center(
        child: Icon(
          Icons.videogame_asset_rounded,
          size: 64,
          color: AppColors.detailsMuted,
        ),
      ),
    );
  }

  Widget _buildArrow(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 22, color: AppColors.backgroundDark),
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_images.length, (index) {
        final active = index == _current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 16 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active
                ? AppColors.detailsYellow
                : Colors.white.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  Widget _buildTrailerButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onWatchTrailer,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF6B2F9C).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'مشاهدة إعلان اللعبة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.play_circle_outline_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

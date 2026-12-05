import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Branded fallback shown when a user has no cover image — or when the image
/// fails to load (offline, dead link…).
///
/// Keeps the profile header looking intentional instead of showing an empty
/// gradient, and stays inside the app theme (purple surface + gold logo).
class ProfileDefaultCover extends StatelessWidget {
  const ProfileDefaultCover({
    super.key,
    this.logoSize = 92,
    this.alignment = const Alignment(0, -0.45),
    this.showBrand = true,
  });

  /// Width/height of the logo watermark.
  final double logoSize;

  /// Where the logo sits inside the cover.
  final Alignment alignment;

  /// Whether to render the logo + app name watermark.
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final deep = Color.lerp(cs.secondary, Colors.black, 0.55) ?? cs.secondary;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(cs.secondary, cs.primary, 0.26) ?? cs.secondary,
            cs.secondary,
            deep,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft golden glows give the flat gradient some depth.
          PositionedDirectional(
            top: -70,
            end: -50,
            child: _Glow(color: cs.primary.withOpacity(0.22), size: 230),
          ),
          PositionedDirectional(
            bottom: -80,
            start: -60,
            child: _Glow(color: cs.primary.withOpacity(0.12), size: 270),
          ),
          // Diagonal sheen.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.white.withOpacity(0.07),
                    Colors.transparent,
                    Colors.white.withOpacity(0.03),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          if (showBrand)
            LayoutBuilder(
              builder: (context, constraints) {
                // The cover shrinks while the hero header collapses; drop the
                // watermark before its column runs out of room.
                if (constraints.maxHeight < logoSize + 24) {
                  return const SizedBox.shrink();
                }
                return Align(
                  alignment: alignment,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/images/logo.svg',
                        width: logoSize,
                        height: logoSize,
                        color: cs.primary.withOpacity(0.55),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Gaming City',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.28),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3.5,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

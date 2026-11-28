import 'package:flutter/material.dart';

import '../../../../core/values/profile_xp_parser.dart';

/// Golden XP bar with a diamond at each end and the current/target labels.
class ProfileXpBar extends StatelessWidget {
  const ProfileXpBar({
    super.key,
    required this.progress,
    this.onSurface = false,
  });

  final XpProgress progress;

  /// When `true` the labels use on-surface colours (used outside the hero).
  final bool onSurface;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelColor = onSurface
        ? cs.onSurfaceVariant
        : Colors.white.withOpacity(0.72);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _diamond(cs),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: progress.fraction,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: [cs.primary.withOpacity(0.85), cs.primary],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withOpacity(0.55),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _diamond(cs),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Text(
              'XP ${progress.current}',
              style: TextStyle(
                color: labelColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              'XP ${progress.target}',
              style: TextStyle(
                color: labelColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _diamond(ColorScheme cs) {
    return Transform.rotate(
      angle: 0.785398,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: cs.primary,
          borderRadius: BorderRadius.circular(1.5),
          boxShadow: [
            BoxShadow(color: cs.primary.withOpacity(0.6), blurRadius: 6),
          ],
        ),
      ),
    );
  }
}

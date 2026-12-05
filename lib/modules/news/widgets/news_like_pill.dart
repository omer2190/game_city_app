import 'package:flutter/material.dart';

import '../../../core/values/app_breakpoints.dart';

/// The article's like control, drawn as one cohesive pill.
///
/// Pure presentation on purpose (no controller / no Get), so the colours can be
/// tested directly and the widget can be reused anywhere.
///
/// A single palette drives every element so the icon, the counter and the label
/// never clash:
/// - not liked → quiet neutral pill with a muted foreground;
/// - liked → the same pill filled with the accent colour and an accent
///   foreground.
class NewsLikePill extends StatelessWidget {
  const NewsLikePill({
    super.key,
    required this.liked,
    required this.count,
    this.onTap,
  });

  final bool liked;
  final int count;
  final VoidCallback? onTap;

  /// Opacity of the pill fill in each state.
  static const double likedFillAlpha = 0.16;
  static const double idleFillAlpha = 0.08;

  /// Opacity of the hairline border in each state.
  static const double likedBorderAlpha = 0.6;
  static const double idleBorderAlpha = 0.16;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDesktop = context.isDesktop;

    // One palette per state: foreground, fill and border are all derived from
    // the same colour.
    final foreground = liked
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;
    final fill = liked
        ? colorScheme.primary.withValues(alpha: likedFillAlpha)
        : colorScheme.onSurface.withValues(alpha: idleFillAlpha);
    final border = liked
        ? colorScheme.primary.withValues(alpha: likedBorderAlpha)
        : colorScheme.onSurface.withValues(alpha: idleBorderAlpha);

    final label = liked ? 'إلغاء الإعجاب' : 'أعجبني';

    return Semantics(
      button: true,
      toggled: liked,
      label: label,
      value: '$count إعجاب',
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 16 : 14,
                vertical: isDesktop ? 10 : 8,
              ),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      liked
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_alt_outlined,
                      key: ValueKey<bool>(liked),
                      size: isDesktop ? 20 : 18,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    compactLikeCount(count),
                    style: TextStyle(
                      color: foreground,
                      fontSize: isDesktop ? 15 : 14,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 1,
                    height: isDesktop ? 16 : 14,
                    color: border,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    // Kept constant so the pill does not jump in width when
                    // the state changes; the fill and the icon show the state.
                    'أعجبني',
                    style: TextStyle(
                      color: foreground,
                      fontSize: isDesktop ? 15 : 14,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `1200` → `1.2 ألف`, so popular articles keep a narrow pill.
String compactLikeCount(int count) {
  if (count < 1000) return '$count';
  final thousands = count / 1000;
  final text = thousands >= 10
      ? thousands.round().toString()
      : thousands.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  return '$text ألف';
}

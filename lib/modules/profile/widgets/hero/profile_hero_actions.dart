import 'package:flutter/material.dart';

/// Circular translucent button used on top of the profile cover.
class ProfileGlassIconButton extends StatelessWidget {
  const ProfileGlassIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.matchTextDirection = false,
    this.size = 34,
    this.iconSize = 17,
    this.badge,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;

  /// Mirrors the icon in RTL (used for the back arrow).
  final bool matchTextDirection;

  final double size;
  final double iconSize;

  /// Optional dot / counter drawn on the top-end corner.
  final Widget? badge;

  /// Icon colour; defaults to white for contrast on the cover.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    Widget button = Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.38),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          child: matchTextDirection
              ? Transform.flip(
                  flipX: Directionality.of(context) == TextDirection.rtl,
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: color ?? Colors.white,
                  ),
                )
              : Icon(icon, size: iconSize, color: color ?? Colors.white),
        ),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }

    if (badge == null) return button;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        PositionedDirectional(top: -2, end: -2, child: badge!),
      ],
    );
  }
}

/// A row of glass buttons: [start] sits on the reading-start side (right in
/// RTL) and [end] on the opposite side.
class ProfileHeroActionRow extends StatelessWidget {
  const ProfileHeroActionRow({
    super.key,
    this.start = const [],
    this.end = const [],
    this.spacing = 8,
  });

  final List<Widget> start;
  final List<Widget> end;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(children: [..._spaced(start), const Spacer(), ..._spaced(end)]);
  }

  List<Widget> _spaced(List<Widget> items) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) children.add(SizedBox(width: spacing));
      children.add(items[i]);
    }
    return children;
  }
}

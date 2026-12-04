import 'package:flutter/material.dart';
import 'package:game_city_app/shared/widgets/my_app_bar.dart';
import '../core/values/app_dimensions.dart';

class LayoutMine extends StatelessWidget {
  const LayoutMine({
    super.key,
    this.body,
    this.showAppBar = true,
    this.fullBleed = false,
    this.padding,
    this.backgroundColor,
  });

  final Widget? body;

  /// Whether the shared app bar is rendered. Profile pages that own a hero
  /// header pass `false` so the cover reaches the status bar.
  final bool showAppBar;

  /// Removes the horizontal page padding so slivers (cover images, grids) can
  /// span the full width.
  final bool fullBleed;

  /// Overrides the default horizontal padding when [fullBleed] is `false`.
  final EdgeInsetsGeometry? padding;

  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final hPadding = fullBleed ? 0.0 : AppDimensions.horizontalPadding(context);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: showAppBar ? myAppBar(context) : null,
      body: Stack(
        children: [
          // Painted BEHIND the content: the old foreground fade was covering
          // the last ~100px of every page and swallowing taps on buttons
          // ("الشريط السفلي متلاصق مع أزرار نهاية الصفحة").
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(context).scaffoldBackgroundColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding:
                padding ??
                EdgeInsets.symmetric(horizontal: hPadding, vertical: 0),
            child: body ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

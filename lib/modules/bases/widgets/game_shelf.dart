import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:game_city_app/shared/widgets/game_card.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../data/models/game_model.dart';
import '../../../shared/widgets/section_header.dart';

/// A home dashboard shelf: section title + one row of poster cards.
///
/// Matches the dashboard design (3 posters per row on phones, more on larger
/// screens) and exposes a "عرض المزيد" action for the full list.
class GameShelf extends StatelessWidget {
  const GameShelf({
    super.key,
    required this.title,
    required this.games,
    this.onGameTap,
    this.onSeeMore,
  });

  final String title;
  final List<Game> games;
  final void Function(Game game)? onGameTap;
  final VoidCallback? onSeeMore;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, onAction: onSeeMore),
        _buildGrid(context),
      ],
    );
  }

  Widget _buildGrid(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final columns = width >= AppBreakpoints.wideBreakpoint
        ? 7
        : width >= AppBreakpoints.tabletBreakpoint
        ? 6
        : width >= AppBreakpoints.mobileBreakpoint
        ? 4
        : 3;

    final spacing = width >= AppBreakpoints.mobileBreakpoint ? 12.0 : 8.0;

    // One horizontally scrollable row sized exactly like the old grid row, so
    // every game returned by the API stays reachable (not just the first 3).
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final itemWidth = availableWidth.isFinite && availableWidth > 0
            ? math.max(
                1.0,
                (availableWidth - spacing * (columns - 1)) / columns,
              )
            : 100.0;
        final itemHeight = itemWidth / 0.63;

        return SizedBox(
          height: itemHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: games.length,
            separatorBuilder: (_, __) => SizedBox(width: spacing),
            itemBuilder: (context, index) {
              final game = games[index];
              return SizedBox(
                width: itemWidth,
                child: GameCard(
                  game: game,
                  onTap: onGameTap == null ? null : () => onGameTap!(game),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

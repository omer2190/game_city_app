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
    final items = games.take(columns).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        childAspectRatio: 0.63,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final game = items[index];
        return GameCard(
          game: game,
          onTap: onGameTap == null ? null : () => onGameTap!(game),
        );
      },
    );
  }
}

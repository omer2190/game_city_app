import 'package:flutter/material.dart';

import '../../../core/values/app_breakpoints.dart';
import '../../../data/models/home_dashboard_model.dart';
import '../../../shared/widgets/section_header.dart';
import 'player_waiting_card.dart';

/// "لاعبون بانتظار انضمامك" — players who share games with the current user.
///
/// Rendered as one row of poster cards matching the dashboard design.
class PlayersWaitingSection extends StatelessWidget {
  const PlayersWaitingSection({
    super.key,
    required this.players,
    this.onSeeMore,
    this.onPlayerTap,
  });

  final List<MatchmakerUser> players;
  final VoidCallback? onSeeMore;
  final void Function(MatchmakerUser player)? onPlayerTap;

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;

    final columns = width >= AppBreakpoints.wideBreakpoint
        ? 7
        : width >= AppBreakpoints.tabletBreakpoint
        ? 6
        : width >= AppBreakpoints.mobileBreakpoint
        ? 4
        : 3;

    final spacing = width >= AppBreakpoints.mobileBreakpoint ? 12.0 : 8.0;
    final items = players.take(columns).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'لاعبون بانتظار انضمامك', onAction: onSeeMore),
        GridView.builder(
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
            final player = items[index];
            return PlayerWaitingCard(
              entry: player,
              onTap: onPlayerTap == null ? null : () => onPlayerTap!(player),
            );
          },
        ),
      ],
    );
  }
}

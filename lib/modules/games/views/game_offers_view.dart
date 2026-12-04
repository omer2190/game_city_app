import 'package:flutter/material.dart';

import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../widgets/games_filter_tab.dart';

/// Shell section that groups the three price-filtered game lists behind a top
/// [TabBar]:
///
/// 0 — «حالية مجانية»  (temporary giveaways)
/// 1 — «مجانية دائمًا» (permanent free-to-play games)
/// 2 — «التخفيضات»     (active discounts / deals)
class GameOffersView extends StatefulWidget {
  const GameOffersView({super.key});

  @override
  State<GameOffersView> createState() => _GameOffersViewState();
}

class _GameOffersViewState extends State<GameOffersView>
    with SingleTickerProviderStateMixin {
  static const _tabs = ['حالية مجانية', 'مجانية دائمًا', 'التخفيضات'];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutMine(
      body: Column(
        children: [
          const Header(title: 'العروض'),
          Container(
            color: colorScheme.secondary.withOpacity(0.35),
            child: TabBar(
              controller: _tabController,
              indicatorColor: colorScheme.primary,
              labelColor: colorScheme.primary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelPadding: const EdgeInsets.symmetric(horizontal: 6),
              tabs: _tabs.map((label) => Tab(text: label)).toList(),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              // The children build lazily and stay alive once visited.
              children: const [
                GamesFilterTab(
                  type: 'giveaways',
                  title: 'حالية مجانية',
                  emptyMessage: 'لا توجد ألعاب مجانية متاحة حالياً',
                ),
                GamesFilterTab(
                  type: 'freeGames',
                  title: 'مجانية دائمًا',
                  emptyMessage: 'لا توجد ألعاب مجانية دائمًا حالياً',
                ),
                GamesFilterTab(
                  type: 'discountedGames',
                  title: 'التخفيضات',
                  emptyMessage: 'لا توجد تخفيضات متاحة حالياً',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

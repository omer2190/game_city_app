import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/news_controller.dart';

/// Top bar of the news page: an always-visible search field with a sort
/// button next to it, followed by the three main tabs
/// (استكشاف / الأخبار / ألعاب قادمة).
///
/// «استكشاف» comes first because it is the default screen: it works for every
/// visitor, including signed-out users with no games in their library.
class NewsHeader extends StatelessWidget {
  final NewsController controller;
  final TextEditingController searchController;

  const NewsHeader({
    super.key,
    required this.controller,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [_buildSearchRow(context), _buildTabs(context)],
    );
  }

  // ── Search + Sort ───────────────────────────────────────────────────

  Widget _buildSearchRow(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final isUpcoming =
          controller.selectedTab.value == NewsController.upcomingTabIndex;

      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: colorScheme.primary.withOpacity(0.2),
                  ),
                ),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) => controller.setSearch(value.trim()),
                  decoration: InputDecoration(
                    hintText: isUpcoming
                        ? 'ابحث عن لعبة قادمة...'
                        : 'ابحث عن خبر...',
                    prefixIcon: const Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    suffixIcon: Obx(
                      () => controller.searchText.value.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: 'مسح البحث',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                searchController.clear();
                                controller.setSearch('');
                              },
                            ),
                    ),
                  ),
                ),
              ),
            ),
            // Upcoming games are always sorted by the nearest release date.
            if (!isUpcoming) ...[
              const SizedBox(width: 8),
              _buildSortButton(context),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSortButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final sortBy = controller.sortBy.value;

      return PopupMenuButton<String>(
        tooltip: 'ترتيب الأخبار',
        initialValue: sortBy,
        onSelected: controller.setSort,
        color: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        itemBuilder: (context) => [
          _buildSortOption(
            context,
            value: 'الأحدث',
            label: 'الأحدث أولاً',
            icon: Icons.new_releases_rounded,
          ),
          _buildSortOption(
            context,
            value: 'الأقدم',
            label: 'الأقدم أولاً',
            icon: Icons.history_rounded,
          ),
        ],
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
          ),
          child: Icon(Icons.sort_rounded, color: colorScheme.primary),
        ),
      );
    });
  }

  PopupMenuItem<String> _buildSortOption(
    BuildContext context, {
    required String value,
    required String label,
    required IconData icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = controller.sortBy.value == value;

    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? colorScheme.primary : null,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (isSelected)
            Icon(Icons.check_rounded, size: 18, color: colorScheme.primary),
        ],
      ),
    );
  }

  // ── Tabs (استكشاف / الأخبار / ألعاب قادمة) ──────────────────────────

  Widget _buildTabs(BuildContext context) {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _buildTabItem(
            context,
            index: NewsController.exploreTabIndex,
            label: 'استكشاف',
            icon: Icons.explore_rounded,
          ),
          _buildTabItem(
            context,
            index: NewsController.forYouTabIndex,
            label: 'الأخبار',
            icon: Icons.newspaper_rounded,
          ),
          _buildTabItem(
            context,
            index: NewsController.upcomingTabIndex,
            label: 'ألعاب قادمة',
            icon: Icons.calendar_month_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context, {
    required int index,
    required String label,
    required IconData icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final isSelected = controller.selectedTab.value == index;
      final contentColor = isSelected
          ? colorScheme.primary
          : colorScheme.onSurfaceVariant;

      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => controller.selectTab(index),
          child: Column(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: contentColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: contentColor,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Underline indicator under the selected tab.
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 3,
                width: isSelected ? 40 : 0,
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

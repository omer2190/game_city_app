/// Responsive navigation shell for Game City App.
///
/// Switches between:
/// - **Mobile** (< 600px): [BottomNavigationBar] with center FAB (current app style)
/// - **Tablet** (600-1024px): Compact [NavigationRail] on left + content on right
/// - **Desktop** (> 1024px): Expanded [DesktopSidebar] on left + content on right
///
/// Usage:
/// ```dart
/// ResponsiveShell(
///   pages: _pages,
///   currentIndex: controller.currentIndex.value,
///   onTabChanged: controller.changePage,
/// )
/// ```
library;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/values/app_breakpoints.dart';
import '../../../core/values/app_colors.dart';
import '../../notifications/controllers/notifications_controller.dart';
import 'desktop_sidebar.dart';

class ResponsiveShell extends StatelessWidget {
  const ResponsiveShell({
    super.key,
    required this.pages,
    required this.currentIndex,
    required this.onTabChanged,
  });

  /// The list of page widgets (same as HomeView._pages).
  final List<Widget> pages;

  /// Currently selected tab index.
  final int currentIndex;

  /// Callback when the user changes tabs.
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width >= AppBreakpoints.tabletBreakpoint) {
          return _buildDesktopLayout(context);
        } else {
          return _buildMobileLayout(context);
        }
      },
    );
  }

  // ── Desktop / Tablet Layout (Sidebar + Content) ──────────────────────────

  Widget _buildDesktopLayout(BuildContext context) {
    final isDesktop = context.isDesktop;

    return Scaffold(
      body: Row(
        children: [
          // Left sidebar
          DesktopSidebar(
            currentIndex: currentIndex,
            onTap: onTabChanged,
            isExpanded: isDesktop,
          ),

          // Main content
          Expanded(child: pages[currentIndex]),
        ],
      ),
    );
  }

  // ── Mobile Layout (BottomNavigationBar + FAB) ────────────────────────────

  Widget _buildMobileLayout(BuildContext context) {
    final notificationsController = Get.find<NotificationsController>();

    // The bar is opaque, so the body must not be extended behind it —
    // otherwise the last rows/buttons of every tab end up hidden under it.
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: _buildBottomNav(context, notificationsController),
    );
  }

  // ── Mobile BottomNavigationBar ────────────────────────────────────────────

  Widget _buildBottomNav(BuildContext context, NotificationsController nc) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) {
        // if (index != 2) {
        onTabChanged(index);
        // }
      },
      elevation: 0,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      backgroundColor: AppColors.surfaceDark2,
      fixedColor: AppColors.surfaceDark2,
      items: [
        BottomNavigationBarItem(
          icon: Icon(
            Icons.home,
            size: 24,
            color: currentIndex == 0
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'الرئيسية',
        ),
        //الدردشات
        BottomNavigationBarItem(
          icon: Icon(
            Icons.chat_bubble_outline,
            size: 24,
            color: currentIndex == 1
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'الدردشات',
        ),
        // الاخبار
        BottomNavigationBarItem(
          icon: Icon(
            Icons.newspaper,
            size: 24,
            color: currentIndex == 2
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'أخبار',
        ),
        // الاعبين
        BottomNavigationBarItem(
          icon: Icon(
            Icons.sports_esports_rounded,
            size: 26,
            color: currentIndex == 3
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'العاب',
        ),
        //الاصدقاء
        BottomNavigationBarItem(
          icon: Icon(
            Icons.people_alt_outlined,
            size: 24,
            color: currentIndex == 4
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'الأصدقاء',
        ),
        // التقويم
        // BottomNavigationBarItem(
        //   icon: Icon(
        //     Icons.timelapse,
        //     size: 24,
        //     color: currentIndex == 5
        //         ? Theme.of(context).colorScheme.primary
        //         : Colors.white,
        //   ),
        //   label: 'تقويم',
        // ),
        // العروض
        BottomNavigationBarItem(
          icon: Icon(
            Icons.local_offer_rounded,
            size: 24,
            color: currentIndex == 5
                ? Theme.of(context).colorScheme.primary
                : Colors.white,
          ),
          label: 'العروض',
        ),
      ],
    );
  }
}

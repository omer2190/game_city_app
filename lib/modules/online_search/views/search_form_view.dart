import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_breakpoints.dart';
import 'package:game_city_app/shared/widgets/widgets.dart';
import 'package:get/get.dart';
import '../matchmaking_controller.dart';
import '../widgets/search_mode_toggle.dart';

class SearchFormView extends StatelessWidget {
  final MatchmakingController controller;
  final Color primary;
  final Color secondary;
  final Color surface;

  const SearchFormView({
    super.key,
    required this.controller,
    required this.primary,
    required this.secondary,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= AppBreakpoints.tabletBreakpoint;

    if (isDesktop) {
      return _buildDesktopLayout(context);
    }
    return _buildMobileLayout(context);
  }

  // ── Desktop Layout (≥1024px) ──────────────────────────────────────────
  Widget _buildDesktopLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Row: Title + Info Button ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('اختر اللعبة', primary, fontSize: 22),
                  IconButton(
                    onPressed: controller.pickGame,
                    icon: Icon(Icons.add_rounded, color: primary, size: 26),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Selected game ──
              _buildSelectedGameCard(isDesktop: true),
              const SizedBox(height: 40),

              // ── Two Column Section ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Left Column: Search Mode ──
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildSectionTitle(
                              'نوع البحث',
                              primary,
                              fontSize: 20,
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              iconSize: 18,
                              onPressed: () {
                                Get.defaultDialog(
                                  title: 'أنواع البحث',
                                  content: Column(
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.person),
                                        title: const Text('أنا لاعب'),
                                        subtitle: const Text(
                                          'تبحث عن لاعبين آخرين للعب معهم',
                                        ),
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.group),
                                        title: const Text('أنا الفريق'),
                                        subtitle: const Text(
                                          'تبحث عن فرق أخرى للتنافس معها',
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.info_outline,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildModeSelectorsDesktop(),
                      ],
                    ),
                  ),

                  const SizedBox(width: 40),

                  // ── Right Column: Notes + Button ──
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(
                          'ملاحظات إضافية',
                          primary,
                          fontSize: 20,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          hintColor: Colors.white,
                          controller: controller.notesController,
                          maxLines: 4,
                          hint: 'أهلاً، أحتاج لاعب محترف لرفع الرنك...',
                          prefixIcon: Icons.edit_note,
                        ),
                        const SizedBox(height: 32),
                        _buildStartButton(),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Mobile / Tablet Layout ────────────────────────────────────────────
  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle('اختر اللعبة', primary),
              IconButton(
                onPressed: controller.pickGame,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSelectedGameCard(isDesktop: false),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildSectionTitle('نوع البحث', primary),
              IconButton(
                iconSize: 16,
                onPressed: () {
                  Get.defaultDialog(
                    title: 'أنواع البحث',
                    content: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.person),
                          title: const Text('أنا لاعب'),
                          subtitle: const Text(
                            'تبحث عن لاعبين آخرين للعب معهم',
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.group),
                          title: const Text('أنا الفريق'),
                          subtitle: const Text('تبحث عن فرق أخرى للتنافس معها'),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(Icons.info_outline, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildModeSelectors(),
          const SizedBox(height: 32),
          _buildSectionTitle('ملاحظات إضافية', primary),
          const SizedBox(height: 12),
          CustomTextField(
            hintColor: Colors.white,
            controller: controller.notesController,
            maxLines: 2,
            hint: 'أهلاً، أحتاج لاعب محترف لرفع الرنك...',
            prefixIcon: Icons.edit_note,
          ),
          const SizedBox(height: 48),
          _buildStartButton(),
        ],
      ),
    );
  }

  // ── Selected Game ─────────────────────────────────────────────────────
  Widget _buildSelectedGameCard({required bool isDesktop}) {
    return Obx(() {
      final game = controller.selectedGame.value;
      final cardHeight = isDesktop ? 116.0 : 96.0;

      if (game == null) {
        return GestureDetector(
          onTap: controller.pickGame,
          child: Container(
            height: cardHeight,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
              border: Border.all(color: Colors.white12),
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_circle_outline_rounded, color: primary),
                  const SizedBox(width: 8),
                  Text(
                    'اختر لعبة من المكتبة',
                    style: TextStyle(
                      color: primary,
                      fontSize: isDesktop ? 15 : 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final image = game.image;
      final genres = game.genres ?? const <String>[];

      return Container(
        height: cardHeight,
        padding: EdgeInsets.all(isDesktop ? 14 : 10),
        decoration: BoxDecoration(
          color: primary.withOpacity(0.10),
          borderRadius: BorderRadius.circular(isDesktop ? 20 : 16),
          border: Border.all(color: primary, width: 1.5),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: cardHeight - (isDesktop ? 28 : 20),
                height: cardHeight - (isDesktop ? 28 : 20),
                child: image != null && image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: image,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            Icon(Icons.sports_esports_rounded, color: primary),
                      )
                    : Icon(Icons.sports_esports_rounded, color: primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title ?? 'لعبة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: primary,
                      fontSize: isDesktop ? 16 : 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (genres.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      genres.take(2).join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            TextButton(
              onPressed: controller.pickGame,
              style: TextButton.styleFrom(foregroundColor: primary),
              child: const Text('تغيير'),
            ),
          ],
        ),
      );
    });
  }

  // ── Mode Selectors (Desktop - horizontal layout with bigger buttons) ──
  Widget _buildModeSelectorsDesktop() {
    return Row(
      children: [
        Expanded(
          child: Obx(
            () => SearchModeToggle(
              label: 'انا لاعب',
              icon: Icons.person,
              isSelected: controller.selectedType.value == 'solo',
              primary: primary,
              surface: surface,
              onTap: () => controller.selectedType.value = 'solo',
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Obx(
            () => SearchModeToggle(
              label: 'انا الفريق',
              icon: Icons.group,
              isSelected: controller.selectedType.value == 'team',
              primary: primary,
              surface: surface,
              onTap: () => controller.selectedType.value = 'team',
            ),
          ),
        ),
      ],
    );
  }

  // ── Mode Selectors (Mobile - original) ───────────────────────────────
  Widget _buildModeSelectors() {
    return Row(
      children: [
        Expanded(
          child: Obx(
            () => SearchModeToggle(
              label: 'انا لاعب',
              icon: Icons.person,
              isSelected: controller.selectedType.value == 'solo',
              primary: primary,
              surface: surface,
              onTap: () => controller.selectedType.value = 'solo',
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Obx(
            () => SearchModeToggle(
              label: 'انا الفريق',
              icon: Icons.group,
              isSelected: controller.selectedType.value == 'team',
              primary: primary,
              surface: surface,
              onTap: () => controller.selectedType.value = 'team',
            ),
          ),
        ),
      ],
    );
  }

  // ── Start Button ─────────────────────────────────────────────────────
  Widget _buildStartButton() {
    return Obx(
      () => CustomButton(
        text: 'بدء البحث',
        onPressed: controller.selectedGame.value == null
            ? null
            : controller.startSearch,
        isLoading: controller.isLoading.value,
        backgroundColor: primary,
        height: 55,
        borderRadius: 16,
      ),
    );
  }

  // ── Section Title ────────────────────────────────────────────────────
  Widget _buildSectionTitle(String title, Color color, {double fontSize = 18}) {
    return Text(
      title,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: color,
        fontFamily: 'Almarai',
      ),
    );
  }
}

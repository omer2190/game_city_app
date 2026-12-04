import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../shared/header.dart';
import '../../../shared/layout_mine.dart';
import '../../../shared/widgets/error_widget.dart' as app_error;
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/widgets.dart';
import '../controllers/game_picker_controller.dart';

/// Game selector opened from the player search page.
///
/// Shows the user's added games (play now / wishlist / liked / completed)
/// first, plus a tab for browsing the full library.
/// Pops with the selected [Game] as the result.
class GamePickerView extends StatefulWidget {
  const GamePickerView({super.key});

  @override
  State<GamePickerView> createState() => _GamePickerViewState();
}

class _GamePickerViewState extends State<GamePickerView> {
  late final GamePickerController controller;

  // Whether this page created the controller (a pushed route owns its own).
  late final bool _ownsController;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsController = !Get.isRegistered<GamePickerController>();
    controller = Get.put(GamePickerController());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    if (_ownsController) {
      Get.delete<GamePickerController>();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      controller.loadMore();
    }
  }

  void _select(Game game) {
    if (game.id == null) return;
    Get.back(result: game);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutMine(
      body: Column(
        children: [
          Header(
            title: 'اختر اللعبة',
            leading: IconButton(
              tooltip: 'رجوع',
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: colorScheme.onSurface,
              ),
              onPressed: () => Get.back(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: CustomTextField(
              controller: _searchController,
              label: 'ابحث في ألعابك أو المكتبة...',
              prefixIcon: Icons.search,
              hintColor: Colors.white,
              onChanged: controller.onSearchChanged,
            ),
          ),
          const SizedBox(height: 10),
          _buildSourceChips(),
          const SizedBox(height: 12),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.games.isEmpty) {
                return const LoadingWidget(message: 'جاري تحميل الألعاب...');
              }

              if (controller.errorMessage.isNotEmpty &&
                  controller.games.isEmpty) {
                return app_error.ErrorWidget(
                  message: controller.errorMessage.value,
                  onRetry: controller.reload,
                );
              }

              if (controller.games.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sports_esports_outlined,
                          size: 64,
                          color: colorScheme.onSurface.withOpacity(0.35),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.source.value.emptyMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final showLoader = controller.isLoadingMore.value;

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: controller.games.length + (showLoader ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == controller.games.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }

                  final game = controller.games[index];
                  return _GamePickerTile(
                    game: game,
                    onTap: () => _select(game),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// Category pills: ألعابي / المكتبة / العب الآن / المفضلة / أحببتها / المكتملة.
  Widget _buildSourceChips() {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: Obx(() {
        // Read the observable during the Obx build. Reading it inside
        // `ListView.itemBuilder` only would register no dependency at build
        // time and GetX would throw "improper use of a GetX".
        final selectedSource = controller.source.value;

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: GamePickerSource.values.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final source = GamePickerSource.values[index];
            final isSelected = selectedSource == source;

            return ChoiceChip(
              label: Text(source.label),
              selected: isSelected,
              onSelected: (_) => controller.selectSource(source),
              backgroundColor: colorScheme.surface,
              selectedColor: colorScheme.primary.withOpacity(0.22),
              checkmarkColor: colorScheme.primary,
              labelStyle: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              side: BorderSide(
                color: isSelected ? colorScheme.primary : Colors.grey.shade700,
              ),
            );
          },
        );
      }),
    );
  }
}

class _GamePickerTile extends StatelessWidget {
  const _GamePickerTile({required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final image = game.image;
    final genres = game.genres ?? const <String>[];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 58,
                    height: 58,
                    child: image != null && image.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: image,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Icon(
                              Icons.gamepad,
                              color: colorScheme.onSurface.withOpacity(0.3),
                            ),
                          )
                        : Icon(
                            Icons.gamepad,
                            color: colorScheme.onSurface.withOpacity(0.3),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title ?? 'بدون عنوان',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (genres.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          genres.take(3).join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_left_rounded, color: colorScheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

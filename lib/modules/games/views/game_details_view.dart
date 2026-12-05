import 'package:flutter/material.dart';
import 'package:game_city_app/core/values/app_breakpoints.dart';
import 'package:game_city_app/core/values/app_colors.dart';
import 'package:game_city_app/shared/widgets/error_widget.dart' as app_error;
import 'package:game_city_app/shared/widgets/widgets.dart' hide ErrorWidget;
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/game_model.dart';
import '../../../data/repositories/game_status_repository.dart';
import '../../../data/repositories/games_repository.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/layout_mine.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../controllers/game_membership_controller.dart';
import '../widgets/game_comments_section.dart';
import '../widgets/game_details_hero.dart';
import '../widgets/similar_games_section.dart';

class GameDetailsView extends StatefulWidget {
  const GameDetailsView({super.key});

  @override
  State<GameDetailsView> createState() => _GameDetailsViewState();
}

class _GameDetailsViewState extends State<GameDetailsView> {
  final GamesRepository _gamesRepository = GamesRepository();
  final GlobalKey<GameCommentsSectionState> _commentsKey =
      GlobalKey<GameCommentsSectionState>();

  late Future<Game?> _gameFuture;
  List<Game> _similarGames = const [];
  String? _similarGenre;
  bool _isLoadingSimilar = false;

  String get gameId {
    final arguments = Get.arguments;
    if (arguments is Map && arguments['gameId'] != null) {
      return arguments['gameId'].toString();
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _gameFuture = _loadGame();
  }

  Future<Game?> _loadGame() async {
    final game = await _gamesRepository.getGameById(gameId);
    if (game != null) {
      _loadSimilarGames(game);
    }
    return game;
  }

  Future<void> _loadSimilarGames(Game game) async {
    if (mounted) {
      setState(() => _isLoadingSimilar = true);
    }

    var games = <Game>[];
    String? genre;
    try {
      for (final item in game.genres ?? const <String>[]) {
        if (item.trim().isNotEmpty) {
          genre = item;
          break;
        }
      }

      final response = await _gamesRepository.searchPersonalizedGames(
        genre: genre,
        limit: 12,
      );
      games = _parseGames(response['items']);

      if (games.isEmpty) {
        final fallback = await _gamesRepository.getGames(type: 'all');
        games = _parseGames(fallback['items']);
      }
    } catch (_) {
      // Related games are optional; keep the rest of the page usable.
    }

    games = games
        .where((item) => item.id != null && item.id != game.id)
        .take(10)
        .toList();

    if (!mounted) return;
    setState(() {
      _similarGames = games;
      _similarGenre = genre;
      _isLoadingSimilar = false;
    });
  }

  List<Game> _parseGames(dynamic items) {
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _openUrl(String? url) async {
    if (url == null || url.trim().isEmpty) {
      Get.snackbar('تنبيه', 'لا يوجد رابط متاح');
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar('تنبيه', 'تعذر فتح الرابط');
    }
  }

  String? _buyUrl(Game game) {
    final dealUrl = game.deal?.url;
    if (dealUrl != null && dealUrl.isNotEmpty) return dealUrl;

    final url = game.url;
    if (url != null && url.isNotEmpty) return url;

    for (final entry in game.rawgStores ?? const []) {
      if (entry is! Map) continue;
      final directUrl = entry['url']?.toString();
      if (directUrl != null && directUrl.isNotEmpty) return directUrl;

      final store = entry['store'];
      if (store is Map) {
        final storeUrl = store['url']?.toString();
        if (storeUrl != null && storeUrl.isNotEmpty) return storeUrl;
      }
    }

    final website = game.rawgWebsite;
    if (website != null && website.isNotEmpty) return website;
    return null;
  }

  void _retry() {
    setState(() {
      _gameFuture = _loadGame();
    });
  }

  void _openComments({bool focusComment = false}) {
    final commentsContext = _commentsKey.currentContext;
    if (commentsContext != null) {
      Scrollable.ensureVisible(
        commentsContext,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _commentsKey.currentState?.openReviewForm(focusComment: focusComment);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return LayoutMine(
          body: FutureBuilder<Game?>(
            future: _gameFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingWidget(
                  message: 'جارٍ تحميل تفاصيل اللعبة...',
                );
              }

              if (snapshot.hasError || snapshot.data == null) {
                return app_error.ErrorWidget(
                  message: 'حدث خطأ أثناء تحميل تفاصيل اللعبة.',
                  onRetry: _retry,
                );
              }

              return _buildContent(snapshot.data!);
            },
          ),
        );
      },
    );
  }

  Widget _buildContent(Game game) {
    final isDesktop = context.isDesktop;
    final horizontal = isDesktop ? 24.0 : 16.0;
    final description = game.description ?? game.rawgDescription ?? '';

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GameDetailsHero(
                game: game,
                rounded: isDesktop,
                onWatchTrailer:
                    game.trailerUrl != null && game.trailerUrl!.isNotEmpty
                    ? () => _openUrl(game.trailerUrl)
                    : null,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _buildTitleBlock(game),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _buildGenres(game),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _buildPriceRow(game),
              ),
              const SizedBox(height: 20),
              _divider(horizontal),
              const SizedBox(height: 18),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _GameActionButtons(game: game),
              ),
              const SizedBox(height: 20),
              if (description.trim().isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal + 6),
                  child: _ExpandableDescription(text: description),
                ),
              const SizedBox(height: 20),
              _divider(horizontal),
              const SizedBox(height: 18),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _buildBuyButton(game),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: _buildSecondaryActions(),
              ),
              const SizedBox(height: 26),
              _buildCommunityRating(game),
              const SizedBox(height: 16),
              _divider(horizontal),
              const SizedBox(height: 16),
              if (!_isLoadingSimilar)
                SimilarGamesSection(
                  games: _similarGames,
                  // Opens the paginated list of the remaining related games
                  // instead of the game library hub.
                  onSeeAll: () => Get.toNamed(
                    AppRoutes.gamesList,
                    arguments: {
                      'type': 'all',
                      'genre': _similarGenre,
                      'excludeGameId': game.id,
                      'title': 'ألعاب مشابهة',
                    },
                  ),
                ),
              if (!_isLoadingSimilar && _similarGames.isNotEmpty)
                const SizedBox(height: 18),
              if (!_isLoadingSimilar && _similarGames.isNotEmpty)
                _divider(horizontal),
              const SizedBox(height: 18),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: GameCommentsSection(
                  key: _commentsKey,
                  game: game,
                  gameId: gameId,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Title / meta ────────────────────────────────────────────────────────

  Widget _buildTitleBlock(Game game) {
    final meta = <Widget>[];
    final developer = game.developer?.trim() ?? '';
    final year = _releaseYear(game.released);
    final rating = game.rating ?? game.internalRating;

    if (developer.isNotEmpty) {
      meta.add(Text(developer.toUpperCase(), style: _metaStyle));
    }
    if (year != null) {
      if (meta.isNotEmpty) meta.add(const _MetaDot());
      meta.add(Text('$year', style: _metaStyle));
    }
    if (rating != null) {
      if (meta.isNotEmpty) meta.add(const _MetaDot());
      meta.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.star_rounded,
              size: 14,
              color: AppColors.detailsYellow,
            ),
            const SizedBox(width: 2),
            Text(rating.toStringAsFixed(1), style: _metaStyle),
          ],
        ),
      );
    }

    return Column(
      children: [
        Text(
          game.title ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: meta,
          ),
        ],
      ],
    );
  }

  static const TextStyle _metaStyle = TextStyle(
    color: AppColors.detailsMuted,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
  );

  Widget _buildGenres(Game game) {
    final genres = (game.genres ?? const <String>[])
        .where((genre) => genre.trim().isNotEmpty)
        .take(4)
        .toList();

    if (genres.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: genres
            .map(
              (genre) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.detailsPurpleDark,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  genre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Price / platforms ───────────────────────────────────────────────────

  Widget _buildPriceRow(Game game) {
    final icons = _platformIcons(game.platforms);
    final price = game.displayPrice;
    final original = _originalPrice(game);
    final isFree = game.isFree == true;

    return Row(
      children: [
        ...icons.map(
          (icon) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Icon(
              icon,
              size: 20,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ),
        const Spacer(),
        if (price != null && price.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: TextStyle(
                  color: isFree
                      ? AppColors.detailsGreen
                      : AppColors.detailsYellow,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (original != null)
                Text(
                  original,
                  style: TextStyle(
                    color: AppColors.detailsMuted.withValues(alpha: 0.7),
                    fontSize: 12,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  String? _originalPrice(Game game) {
    if (!game.hasDiscount) return null;
    final original = game.displayOriginalPrice;
    final current = game.displayPrice;
    if (original == null || original.isEmpty || original == current) {
      return null;
    }
    return original;
  }

  List<IconData> _platformIcons(List<String>? platforms) {
    if (platforms == null) return const [];

    final icons = <IconData>{};
    for (final platform in platforms) {
      final value = platform.toLowerCase();
      if (value.contains('pc') || value.contains('windows')) {
        icons.add(Icons.desktop_windows_rounded);
      } else if (value.contains('mac') || value.contains('apple')) {
        icons.add(Icons.apple_rounded);
      } else if (value.contains('linux')) {
        icons.add(Icons.terminal_rounded);
      } else if (value.contains('android') || value.contains('mobile')) {
        icons.add(Icons.phone_android_rounded);
      } else if (value.contains('ios') || value.contains('iphone')) {
        icons.add(Icons.phone_iphone_rounded);
      } else if (value.contains('xbox') ||
          value.contains('playstation') ||
          value.contains('switch') ||
          value.contains('nintendo')) {
        icons.add(Icons.sports_esports_rounded);
      } else {
        icons.add(Icons.devices_other_rounded);
      }
    }
    return icons.take(4).toList();
  }

  // ── Buy / secondary actions ─────────────────────────────────────────────

  Widget _buildBuyButton(Game game) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openUrl(_buyUrl(game)),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8C4BC6), Color(0xFF6A2C9E)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.detailsPurple.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.4),
                ),
                child: const Icon(
                  Icons.attach_money_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'شراء اللعبة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryActions() {
    return Row(
      children: [
        Expanded(
          child: _SecondaryButton(
            label: 'تعليق',
            icon: Icons.chat_bubble_outline_rounded,
            onTap: () => _openComments(focusComment: true),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SecondaryButton(
            label: 'قيّم',
            icon: Icons.star_border_rounded,
            onTap: () => _openComments(),
          ),
        ),
      ],
    );
  }

  // ── Community rating ────────────────────────────────────────────────────

  Widget _buildCommunityRating(Game game) {
    final value = _communityRating(game);

    return Column(
      children: [
        const Text(
          'تقييم المجتمع',
          style: TextStyle(
            color: AppColors.detailsMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(10, (index) {
              final filled = value >= index + 1;
              final half = !filled && value >= index + 0.5;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: Icon(
                  filled
                      ? Icons.star_rounded
                      : half
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
                  color: AppColors.detailsYellow,
                  size: 26,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  double _communityRating(Game game) {
    double? value;
    if (game.internalRating != null && game.internalRating! > 0) {
      value = game.internalRating! * 2;
    } else if (game.rating != null) {
      value = game.rating! * 2;
    } else if (game.metacritic != null) {
      value = game.metacritic! / 10;
    }
    return (value ?? 0).clamp(0, 10).toDouble();
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  Widget _divider(double horizontal) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal),
      child: Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
    );
  }

  int? _releaseYear(String? released) {
    if (released == null || released.isEmpty) return null;
    return DateTime.tryParse(released)?.year;
  }
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class _MetaDot extends StatelessWidget {
  const _MetaDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.detailsMuted.withValues(alpha: 0.7),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _GameActionButtons extends StatefulWidget {
  const _GameActionButtons({required this.game});

  final Game game;

  @override
  State<_GameActionButtons> createState() => _GameActionButtonsState();
}

class _GameActionButtonsState extends State<_GameActionButtons> {
  final GameStatusRepository _statusRepository = GameStatusRepository();

  bool _liked = false;
  bool _isLoading = true;
  bool _isSaving = false;

  GameMembershipController? get _membership =>
      Get.isRegistered<GameMembershipController>()
      ? Get.find<GameMembershipController>()
      : null;

  String? get _gameId {
    final id = widget.game.id;
    return id == null || id.isEmpty ? null : id;
  }

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final gameId = _gameId;
    if (gameId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final status = await _statusRepository.getStatus(gameId);
      if (!mounted) return;
      _membership?.setFlags(
        gameId,
        liked: status.liked,
        inPlayNow: status.inPlayNow,
      );
      setState(() {
        _liked = status.liked;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleLiked() async {
    final gameId = _gameId;
    if (gameId == null) {
      Get.snackbar('تنبيه', 'تعذر تحديث حالة اللعبة');
      return;
    }
    if (_isSaving) return;

    final previousLiked = _liked;

    // تحديث تفاؤلي فوري
    setState(() {
      _isSaving = true;
      _liked = !_liked;
    });

    try {
      final status = await _statusRepository.toggleLiked(gameId);
      if (!mounted) return;
      _membership?.setFlags(
        gameId,
        liked: status.liked,
        inPlayNow: status.inPlayNow,
      );
      setState(() {
        _liked = status.liked;
        _isSaving = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _liked = previousLiked;
        _isSaving = false;
      });
      Get.snackbar('خطأ', 'تعذر تحديث المفضلة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final membership = _membership;
    final gameId = _gameId;

    final saveButton = gameId == null
        ? _ActionButton(
            color: AppColors.detailsYellow,
            foreground: const Color(0xFF2B1548),
            icon: Icons.bookmark_border_rounded,
            label: 'الأمنيات',
            onTap: () => Get.snackbar('تنبيه', 'تعذر حفظ اللعبة'),
          )
        : Obx(() {
            final saved = membership != null
                ? membership.stateOf(gameId).inWishlist
                : Get.isRegistered<WishlistController>()
                ? Get.find<WishlistController>().isInWishlist(gameId)
                : false;

            return _ActionButton(
              color: AppColors.detailsYellow,
              foreground: const Color(0xFF2B1548),
              icon: saved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              label: 'الأمنيات',
              onTap: () {
                if (membership != null) {
                  membership.toggleWishlist(widget.game);
                } else if (Get.isRegistered<WishlistController>()) {
                  Get.find<WishlistController>().toggleWishlist(gameId);
                }
              },
            );
          });

    final busy = _isLoading || _isSaving;

    final favoriteButton = _ActionButton(
      color: AppColors.detailsRed,
      foreground: Colors.white,
      icon: _isLoading
          ? Icons.hourglass_empty_rounded
          : _liked
          ? Icons.favorite_rounded
          : Icons.favorite_border_rounded,
      label: 'المفضلة',
      onTap: busy ? null : _toggleLiked,
    );

    final completedButton = gameId == null
        ? _ActionButton(
            color: AppColors.detailsGreen,
            foreground: Colors.white,
            icon: Icons.check_circle_outline_rounded,
            label: 'أكملتها',
            onTap: () => Get.snackbar('تنبيه', 'تعذر تحديث القائمة'),
          )
        : Obx(() {
            final inPlayNow = membership != null
                ? membership.stateOf(gameId).inPlayNow
                : widget.game.isInPlayNow;

            return _ActionButton(
              color: AppColors.detailsGreen,
              foreground: Colors.white,
              icon: _isLoading
                  ? Icons.hourglass_empty_rounded
                  : inPlayNow
                  ? Icons.check_circle_rounded
                  : Icons.check_circle_outline_rounded,
              label: 'أكملتها',
              onTap: busy || membership == null
                  ? null
                  : () => membership.togglePlayNow(widget.game),
            );
          });

    return Row(
      children: [
        Expanded(child: saveButton),
        const SizedBox(width: 10),
        Expanded(child: favoriteButton),
        const SizedBox(width: 10),
        Expanded(child: completedButton),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final Color foreground;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? color.withValues(alpha: 0.6) : color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.detailsPurpleDark,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: Colors.white),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpandableDescription extends StatefulWidget {
  const _ExpandableDescription({required this.text});

  final String text;

  @override
  State<_ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<_ExpandableDescription> {
  static const int _maxLines = 6;
  static const TextStyle _style = TextStyle(
    color: AppColors.detailsMuted,
    fontSize: 13.5,
    height: 1.9,
  );

  bool _expanded = false;
  bool _isOverflowing = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_expanded && constraints.maxWidth > 0) {
          final painter = TextPainter(
            text: TextSpan(text: widget.text, style: _style),
            maxLines: _maxLines,
            textDirection: Directionality.of(context),
          )..layout(maxWidth: constraints.maxWidth);

          final overflows = painter.didExceedMaxLines;
          if (overflows != _isOverflowing) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _isOverflowing = overflows);
            });
          }
        }

        return Column(
          children: [
            Text(
              widget.text,
              textAlign: TextAlign.center,
              maxLines: _expanded ? null : _maxLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
              style: _style,
            ),
            if (_isOverflowing || _expanded)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.detailsYellow,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                ),
                child: Text(
                  _expanded ? 'عرض أقل' : 'عرض المزيد',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

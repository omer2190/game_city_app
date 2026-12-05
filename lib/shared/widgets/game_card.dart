import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models/game_model.dart';
import 'game_state_badges.dart';

/// The single game tile used by every screen in the app.
///
/// The defaults reproduce the compact poster (cover + membership badges +
/// rating chip). Screens opt into the richer variants with [showTitle],
/// [showPrice], [showDealBadge], [showWishlistButton], [actions] and [footer]
/// instead of shipping their own card.
class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.game,
    this.onTap,
    this.showTitle = false,
    this.showPrice = false,
    this.showDealBadge = false,
    this.showWishlistButton = false,
    this.showMembershipBadges = true,
    this.showRating = true,
    this.showRemainingDays = true,
    this.stateOverride,
    this.footer,
    this.actions = const <Widget>[],
    this.borderRadius = 8,
    this.backgroundColor,
    this.semanticLabel,
  });

  /// Game rendered by the card.
  final Game game;

  /// Called when the poster itself is tapped.
  final VoidCallback? onTap;

  /// Draws [Game.title] over the cover.
  final bool showTitle;

  /// Draws the price (and the struck-through original price) over the cover.
  final bool showPrice;

  /// Draws the free / discount / coming-soon badge in the top corner.
  final bool showDealBadge;

  /// Kept for source compatibility with older call sites: the wishlist toggle
  /// moved to the shared [GameStateBadges] row plus each screen's own buttons.
  final bool showWishlistButton;

  /// Draws the liked / wishlist / completed chips.
  final bool showMembershipBadges;

  /// Draws the rating (bottom chip in compact mode, inline in rich mode).
  final bool showRating;

  /// Draws the days-left chip for calendar (coming-soon) games.
  ///
  /// The chip is rendered only when the game is actually upcoming, i.e. it has
  /// `status == 'coming_soon'` or a release date in the future.
  final bool showRemainingDays;

  /// Renders the membership chips from these flags instead of the
  /// [GameMembershipController] (used for another user's profile).
  final GameUserState? stateOverride;

  /// Optional strip under the poster (e.g. a countdown).
  final Widget? footer;

  /// Extra circular buttons stacked under the wishlist toggle.
  final List<Widget> actions;

  /// Poster corner radius.
  final double borderRadius;

  /// Card background behind the footer. Defaults to transparent.
  final Color? backgroundColor;

  /// Accessibility label. Defaults to the game title.
  final String? semanticLabel;

  static const Color ratingColor = Color.fromRGBO(204, 175, 44, 1);
  static const Color priceColor = Color(0xFF4ADE80);
  static const Color discountColor = Color(0xFFB3283F);
  static const Color freeColor = Color(0xFF2E9E5B);
  static const Color soonColor = Color(0xFFD97706);

  @override
  State<GameCard> createState() => _GameCardState();
}

/// Time left until a calendar game is released.
class _RemainingTime {
  const _RemainingTime({required this.days, required this.hours});

  final int days;
  final int hours;
}

class _GameCardState extends State<GameCard> {
  bool _isHovered = false;

  Game get _game => widget.game;

  /// Rich mode draws the bottom scrim and the inline info column.
  bool get _isRich =>
      widget.showTitle ||
      widget.showPrice ||
      widget.showDealBadge ||
      widget.actions.isNotEmpty ||
      widget.footer != null;

  double? get _rating {
    final rating = _game.rating ?? _game.internalRating;
    if (rating == null || rating <= 0) return null;
    return rating;
  }

  /// Days left until the game shows up in the calendar.
  ///
  /// Returns `null` when the card should not show the chip: the feature is
  /// disabled, the game is already released, or it has no date at all.
  _RemainingTime? get _remainingTime {
    if (!widget.showRemainingDays) return null;

    final releaseDate = _parseDate(_game.released);
    final upcoming =
        _game.status == 'coming_soon' ||
        (releaseDate != null && releaseDate.isAfter(DateTime.now()));
    if (!upcoming) return null;

    // `released` is the calendar date; deals fall back to their expiry, the
    // same way the coming-soon page does.
    final target = releaseDate ?? _parseDate(_game.deal?.expiry);
    if (target == null) return null;

    final difference = target.difference(DateTime.now());
    if (difference.isNegative || difference == Duration.zero) return null;

    return _RemainingTime(
      days: difference.inDays,
      hours: difference.inHours % 24,
    );
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Arabic label for the days-left chip, e.g. «متبقي 12 يوماً».
  String? get _remainingLabel {
    final time = _remainingTime;
    if (time == null) return null;

    if (time.days >= 1) return 'متبقي ${_arabicDays(time.days)}';
    if (time.hours >= 1) return 'متبقي ${_arabicHours(time.hours)}';
    return 'متبقي أقل من ساعة';
  }

  String _arabicDays(int days) {
    if (days == 1) return 'يوم واحد';
    if (days == 2) return 'يومان';
    if (days <= 10) return '$days أيام';
    return '$days يوماً';
  }

  String _arabicHours(int hours) {
    if (hours == 1) return 'ساعة واحدة';
    if (hours == 2) return 'ساعتان';
    if (hours <= 10) return '$hours ساعات';
    return '$hours ساعة';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    final radius = BorderRadius.circular(widget.borderRadius);

    return Semantics(
      label: widget.semanticLabel ?? _game.title ?? 'لعبة',
      button: widget.onTap != null,
      child: MouseRegion(
        onEnter: isDesktop ? (_) => setState(() => _isHovered = true) : null,
        onExit: isDesktop ? (_) => setState(() => _isHovered = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: _isHovered
              ? Matrix4.translationValues(0, -4, 0)
              : Matrix4.identity(),
          decoration: BoxDecoration(borderRadius: radius),
          child: Material(
            color: widget.backgroundColor ?? Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: radius,
              child: widget.footer == null
                  ? _buildPoster(context)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _buildPoster(context)),
                        widget.footer!,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Poster ───────────────────────────────────────────────────────────────

  Widget _buildPoster(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 8.0,
            bottom: 8.0,
            left: 4.0,
            right: 4.0,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: _buildCover(context),
          ),
        ),
        if (_isRich) _buildScrim(),
        if (widget.showDealBadge && _badgeLabel != null)
          PositionedDirectional(top: 6, start: 6, child: _buildBadge()),
        if (widget.actions.isNotEmpty) _buildActions(),

        // Physical bottom-right corner, as requested (not directional).
        // Painted inside the exact same padding + rounded clip as the cover,
        // so the fade melts into the artwork and no overlay edge shows.
        if (_showPriceOverlay)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(
                top: 8.0,
                bottom: 8.0,
                left: 4.0,
                right: 4.0,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: IgnorePointer(child: _buildPriceOverlay()),
                ),
              ),
            ),
          ),

        if (_isRich)
          _buildRichInfo(context)
        else ...[
          if (widget.showMembershipBadges)
            PositionedDirectional(
              top: 0,
              end: 6,
              // Several chips would overflow a narrow poster; scaling down
              // keeps every flag visible without clipping.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.topEnd,
                child: GameStateBadges(
                  gameId: _game.id,
                  size: 25,
                  state: widget.stateOverride,
                ),
              ),
            ),
          if (_remainingLabel != null)
            PositionedDirectional(
              bottom: 0,
              start: 8,
              end: 8,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _buildRemainingDaysChip(),
              ),
            ),
          if (_rating != null)
            PositionedDirectional(
              bottom: 8,
              end: 8,
              child: _buildRatingChip(context),
            ),
        ],

        // Rich cards mark the membership at the opposite corner of the action
        // buttons: the bottom is already used by the title, rating and price,
        // so drawing them there would crowd the card.
        if (_isRich && widget.showMembershipBadges)
          PositionedDirectional(
            top: widget.showDealBadge && _badgeLabel != null ? 30 : 6,
            start: 6,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.topStart,
              child: GameStateBadges(
                gameId: _game.id,
                size: 18,
                spacing: 3,
                gap: 0,
                state: widget.stateOverride,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildScrim() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 96,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withOpacity(0.92),
                Colors.black.withOpacity(0.45),
                Colors.transparent,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  /// Title / price / rating / badges drawn over the scrim.
  Widget _buildRichInfo(BuildContext context) {
    final hasTitle =
        widget.showTitle && (_game.title?.trim().isNotEmpty ?? false);
    final hasRating = widget.showRating && _rating != null;
    final hasRemaining = _remainingLabel != null;

    return PositionedDirectional(
      start: 8,
      end: 8,
      bottom: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasRemaining) ...[
            Center(child: _buildRemainingDaysChip()),
            const SizedBox(height: 4),
          ],
          if (hasTitle)
            Padding(
              // Keeps the physical bottom-right corner free for the price
              // overlay that is painted above the scrim.
              padding: const EdgeInsets.only(right: 58),
              child: Text(
                _game.title!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                ),
              ),
            ),
          if (hasRating)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.only(top: 3, bottom: 6),
                child: _buildRatingChip(context),
              ),
            )
          else if (hasTitle)
            const SizedBox(height: 6),
        ],
      ),
    );
  }

  // ── Cover ────────────────────────────────────────────────────────────────

  Widget _buildCover(BuildContext context) {
    final image = _game.image;
    if (image == null || image.trim().isEmpty) {
      return _buildCoverFallback(context, showTitle: !widget.showTitle);
    }

    return CachedNetworkImage(
      imageUrl: image,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      placeholder: (_, __) => _buildCoverFallback(context, showTitle: false),
      errorWidget: (_, __, ___) =>
          _buildCoverFallback(context, showTitle: !widget.showTitle),
    );
  }

  Widget _buildCoverFallback(BuildContext context, {required bool showTitle}) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withOpacity(0.35),
            colorScheme.secondary,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Center(
          child: showTitle
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sports_esports_rounded,
                      size: 26,
                      color: Colors.white.withOpacity(0.35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _game.title ?? '',
                      maxLines: 3,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                )
              : Icon(
                  Icons.sports_esports_rounded,
                  size: 26,
                  color: Colors.white.withOpacity(0.2),
                ),
        ),
      ),
    );
  }

  // ── Overlays ─────────────────────────────────────────────────────────────

  String? get _badgeLabel {
    final cut = _game.discountPercent;
    if (_game.isFreeGame) return 'مجاني';
    if (cut != null && cut > 0) return 'خصم $cut%';
    if (_game.status == 'coming_soon') return 'قريباً';
    return null;
  }

  Color get _badgeColor {
    final cut = _game.discountPercent;
    if (_game.isFreeGame) return GameCard.freeColor;
    if (cut != null && cut > 0) return GameCard.discountColor;
    return GameCard.soonColor;
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: _badgeColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _badgeLabel!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }

  /// Days-left chip shown for calendar (coming-soon) games.
  Widget _buildRemainingDaysChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.hourglass_bottom_rounded,
            size: 10,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              _remainingLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    // Membership chips of rich cards sit at the top-start corner, so the
    // top-end column can start at the very top.
    return PositionedDirectional(
      top: 6,
      end: 6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            widget.actions[i],
          ],
        ],
      ),
    );
  }

  // ── Price & rating ───────────────────────────────────────────────────────

  /// Draws the bottom-right overlay only for cards that opted into prices and
  /// whose game is currently free or discounted.
  bool get _showPriceOverlay {
    if (!widget.showPrice) return false;
    return _game.isFreeGame || _game.hasDiscount;
  }

  /// Bottom-right price overlay:
  /// - discounted: new price + struck-through old price (or just the cut %),
  ///   on a golden-yellow gradient;
  /// - currently free: «مجاني» on a red gradient.
  ///
  /// A [RadialGradient] anchored to the bottom-right corner is used on purpose:
  /// it reaches full transparency well before the overlay's top/left edges, so
  /// the colour dissolves into the cover image with a strong, borderless fade
  /// (a linear gradient would leave a visible hard edge at its end).
  Widget _buildPriceOverlay() {
    final isFree = _game.isFreeGame;
    final newPrice = _game.displayPrice;
    final oldPrice = _game.displayOriginalPrice;
    final cut = _game.discountPercent;

    final showBothPrices =
        !isFree &&
        newPrice != null &&
        newPrice.trim().isNotEmpty &&
        oldPrice != null &&
        oldPrice.trim().isNotEmpty &&
        oldPrice != newPrice;
    final discountLabel = cut != null && cut > 0 ? 'خصم $cut%' : null;

    final textColor = isFree ? Colors.white : const Color(0xFF4A2B00);

    final coreColor = isFree
        ? const Color.fromRGBO(208, 17, 17, 1)
        : const Color.fromRGBO(204, 175, 44, 1);
    final glowColor = isFree
        ? const Color.fromRGBO(208, 17, 17, 0)
        : const Color.fromRGBO(204, 175, 44, 0);

    return SizedBox(
      // Fixed box, much larger than the text: the radial gradient is fully
      // transparent before this box's own edges, so no hard edge is visible.
      width: double.infinity,
      height: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            // center: Alignment.bottomRight,
            // radius: 3.2,
            begin: Alignment.bottomRight,
            end: Alignment.center,
            colors: [
              coreColor,
              glowColor,
              // glowColor.withValues(alpha: 0.24),
              // glowColor.withValues(alpha: 0.0),
            ],
            stops: const [
              0.0, 1.0,
              //  0.66, 0.95
            ],
          ),
        ),
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 9, bottom: 9),
            // Shrinks instead of overflowing on very narrow cards.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomRight,
              child: isFree
                  ? Text(
                      'مجاني',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        shadows: const [
                          Shadow(color: Colors.black45, blurRadius: 2),
                        ],
                      ),
                    )
                  : showBothPrices
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          oldPrice,
                          style: TextStyle(
                            color: textColor.withOpacity(0.7),
                            fontSize: 10,
                            decoration: TextDecoration.lineThrough,
                            // decorationColor: textColor.withOpacity(0.7),
                            // height: 1.2,
                          ),
                        ),
                        Text(
                          newPrice,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            shadows: const [
                              Shadow(color: Colors.white38, blurRadius: 2),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Text(
                      discountLabel ?? newPrice ?? '',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        shadows: const [
                          Shadow(color: Colors.white38, blurRadius: 2),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingChip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.8),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _rating!.toStringAsFixed(1),
            style: const TextStyle(color: Colors.white, fontSize: 8),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star, size: 10, color: Colors.yellowAccent),
        ],
      ),
    );
  }
}

/// Circular button used for the card overlays (wishlist, play-now, …).
///
/// Use it in [GameCard.actions] so every overlay button looks the same.
class GameCardActionButton extends StatelessWidget {
  const GameCardActionButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.color = Colors.white,
    this.backgroundColor,
    this.size = 22,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color color;
  final Color? backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ?? Colors.black.withOpacity(0.38),
          border: Border.all(color: Colors.white24, width: 0.6),
        ),
        child: Icon(icon, size: size * 0.6, color: color),
      ),
    );

    final label = tooltip;
    if (label == null) return button;
    return Tooltip(message: label, child: button);
  }
}

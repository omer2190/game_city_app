import 'package:flutter/material.dart';

/// Glass "bio" card used inside the profile hero.
///
/// The bio is clipped to [collapsedLines] lines; when it does not fit, a
/// "عرض المزيد" toggle expands it in place. Passing [onEdit] adds an inline
/// edit button and turns an empty bio into a compact "add a bio" call to
/// action — visitors simply get nothing when the bio is empty.
class ProfileBioCard extends StatefulWidget {
  const ProfileBioCard({
    super.key,
    required this.bio,
    this.onEdit,
    this.collapsedLines = 3,
    this.title = 'نبذة',
    this.emptyLabel = 'أضف نبذة عنك...',
    this.moreLabel = 'عرض المزيد',
    this.lessLabel = 'عرض أقل',
  });

  final String? bio;

  /// Owner-only action; when null the card is read-only.
  final VoidCallback? onEdit;

  final int collapsedLines;
  final String title;
  final String emptyLabel;
  final String moreLabel;
  final String lessLabel;

  @override
  State<ProfileBioCard> createState() => _ProfileBioCardState();
}

class _ProfileBioCardState extends State<ProfileBioCard> {
  static const _cardKey = Key('profile_bio_card');
  static const _textKey = Key('profile_bio_text');
  static const _toggleKey = Key('profile_bio_toggle');
  static const _animationDuration = Duration(milliseconds: 220);

  bool _expanded = false;

  String get _bio => widget.bio?.trim() ?? '';
  bool get _hasBio => _bio.isNotEmpty;

  TextStyle get _textStyle => TextStyle(
    color: Colors.white.withOpacity(0.82),
    fontSize: 12.5,
    height: 1.45,
  );

  @override
  void didUpdateWidget(covariant ProfileBioCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A different bio (e.g. right after editing) starts collapsed again.
    if (oldWidget.bio != widget.bio) _expanded = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasBio) {
      if (widget.onEdit == null) return const SizedBox.shrink();
      return _buildEmptyCard(context);
    }

    final cs = Theme.of(context).colorScheme;
    final style = _textStyle;

    return Container(
      key: _cardKey,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.format_quote_rounded, size: 14, color: cs.primary),
              const SizedBox(width: 6),
              Text(
                widget.title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.66),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (widget.onEdit != null)
                _CardIconAction(
                  icon: Icons.edit_outlined,
                  tooltip: 'تعديل النبذة',
                  onTap: widget.onEdit!,
                ),
            ],
          ),
          const SizedBox(height: 3),
          LayoutBuilder(
            builder: (context, constraints) {
              final showsToggle =
                  _expanded ||
                  _exceedsMaxLines(context, constraints.maxWidth, style);

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedSize(
                    duration: _animationDuration,
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional.topCenter,
                    child: Text(
                      _bio,
                      key: _textKey,
                      maxLines: _expanded ? null : widget.collapsedLines,
                      overflow: _expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: style,
                    ),
                  ),
                  if (showsToggle) ...[
                    const SizedBox(height: 2),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        button: true,
                        child: GestureDetector(
                          key: _toggleKey,
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 3,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _expanded
                                      ? widget.lessLabel
                                      : widget.moreLabel,
                                  style: TextStyle(
                                    color: cs.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Icon(
                                  _expanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size: 15,
                                  color: cs.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Empty bio: owners get a tappable call to action so the feature stays
  /// discoverable.
  Widget _buildEmptyCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      key: _cardKey,
      color: Colors.black.withOpacity(0.24),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onEdit,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                size: 16,
                color: cs.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.emptyLabel,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.62),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Measures the bio against [collapsedLines] without rendering it twice.
  bool _exceedsMaxLines(
    BuildContext context,
    double maxWidth,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: _bio, style: style),
      maxLines: widget.collapsedLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxWidth);
    final overflows = painter.didExceedMaxLines;
    painter.dispose();
    return overflows;
  }
}

class _CardIconAction extends StatelessWidget {
  const _CardIconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 16,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(icon, size: 15, color: Colors.white.withOpacity(0.66)),
        ),
      ),
    );
  }
}

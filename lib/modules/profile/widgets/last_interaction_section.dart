import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/models/profile_interaction_model.dart';
import 'profile_section_header.dart';

/// "آخر تفاعل" card: the user's latest review / message.
///
/// Collapses to nothing when no real interaction is available, so the section
/// never shows placeholder content.
class LastInteractionSection extends StatelessWidget {
  const LastInteractionSection({
    super.key,
    this.interaction,
    this.title = 'آخر تفاعل',
  });

  final ProfileInteraction? interaction;
  final String title;

  /// Whether the section would render anything for [interaction].
  static bool hasData(ProfileInteraction? interaction) =>
      interaction != null && interaction.hasContent;

  @override
  Widget build(BuildContext context) {
    final data = interaction;
    if (data == null || !data.hasContent) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(title: title),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                cs.secondary,
                Color.lerp(cs.secondary, cs.surface, 0.55) ?? cs.surface,
                cs.surface,
              ],
            ),
            border: Border.all(color: cs.primary.withOpacity(0.14)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPoster(data.game?.image, cs),
              const SizedBox(width: 10),
              Expanded(child: _buildDetails(context, data, cs)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetails(
    BuildContext context,
    ProfileInteraction data,
    ColorScheme cs,
  ) {
    final date = data.createdAt;
    final text = data.text?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (data.rating != null) _ratingChip(data.rating!, cs),
            const Spacer(),
            if (data.userName != null && data.userName!.trim().isNotEmpty)
              Flexible(
                child: Text(
                  data.userName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (data.avatarUrl != null && data.avatarUrl!.isNotEmpty) ...[
              const SizedBox(width: 6),
              CircleAvatar(
                radius: 13,
                backgroundColor: cs.primary.withOpacity(0.15),
                backgroundImage: CachedNetworkImageProvider(data.avatarUrl!),
              ),
            ],
          ],
        ),
        if (date != null) ...[
          const SizedBox(height: 2),
          Text(
            DateFormat('yyyy/M/d').format(date),
            style: TextStyle(
              color: cs.onSurfaceVariant.withOpacity(0.6),
              fontSize: 10,
            ),
          ),
        ],
        if (text != null && text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.85),
              fontSize: 11.5,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }

  Widget _ratingChip(double rating, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 11, color: Colors.amber),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoster(String? image, ColorScheme cs) {
    const width = 62.0;
    const height = 84.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: image == null || image.isEmpty
            ? _placeholder(cs)
            : CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, __) => _placeholder(cs),
                errorWidget: (_, __, ___) => _placeholder(cs),
              ),
      ),
    );
  }

  Widget _placeholder(ColorScheme cs) {
    return Container(
      color: cs.secondary.withOpacity(0.45),
      child: Icon(
        Icons.sports_esports_rounded,
        size: 22,
        color: Colors.white.withOpacity(0.3),
      ),
    );
  }
}

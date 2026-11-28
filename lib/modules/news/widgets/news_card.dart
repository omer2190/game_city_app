import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/models/news_model.dart';

class NewsCard extends StatelessWidget {
  final News news;

  /// Aspect ratio of the card. The news page keeps the 16/9 default, while
  /// the home dashboard rows pass tighter ratios so the 3+2 layout fits.
  final double aspectRatio;

  /// Shows the "why am I seeing this" chip (personalized feed only).
  final bool showMatch;

  const NewsCard({
    super.key,
    required this.news,
    this.aspectRatio = 16 / 9,
    this.showMatch = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed('/news-details', arguments: news),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: _buildImageStack(context),
        ),
      ),
    );
  }

  Widget _buildImageStack(BuildContext context) {
    final imageUrl = (news.images != null && news.images!.isNotEmpty)
        ? news.images!.first
        : null;

    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            CachedNetworkImage(
              imageUrl: imageUrl,
              placeholder: (context, url) => Container(
                color: Colors.grey[900],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[900],
                child: const Icon(Icons.error, color: Colors.red),
              ),
              width: double.infinity,
              fit: BoxFit.fitWidth,
            )
          else
            Container(
              color: Colors.grey[900],
              child: Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey[600],
                size: 48,
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  tileMode: TileMode.clamp,
                  stops: const [0.0, 0.9],
                  colors: [
                    Theme.of(context).colorScheme.secondary,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 8,
            right: 8,
            child: Text(
              news.title ?? 'بدون عنوان',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
            ),
          ),
          if (showMatch && (news.match?.hasContent ?? false))
            Positioned(
              top: 10,
              left: 8,
              right: 8,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _buildMatchChip(context),
              ),
            ),
        ],
      ),
    );
  }

  // ── "Because you play …" chip ────────────────────────────────────────

  Widget _buildMatchChip(BuildContext context) {
    final match = news.match;
    if (match == null) return const SizedBox.shrink();

    final label = match.primaryGameTitle ?? match.reasonLabel;
    if (label == null || label.isEmpty) return const SizedBox.shrink();

    final reason = match.reasonLabel;
    final text = reason != null && match.primaryGameTitle != null
        ? '$label · $reason'
        : label;

    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sports_esports_rounded,
            size: 12,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

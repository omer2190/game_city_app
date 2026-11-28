import 'package:flutter/material.dart';

import '../../../data/models/news_model.dart';
import '../../../shared/widgets/section_header.dart';
import '../../news/widgets/news_card.dart';

/// "أخبار رائجة" — one wide hero news followed by two smaller cards,
/// matching the dashboard design.
class TrendingNewsSection extends StatelessWidget {
  const TrendingNewsSection({super.key, required this.news, this.onSeeMore});

  final List<News> news;
  final VoidCallback? onSeeMore;

  /// Total number of news shown: 1 hero + 2 compact cards.
  static const int maxItems = 3;

  @override
  Widget build(BuildContext context) {
    if (news.isEmpty) return const SizedBox.shrink();

    final items = news.take(maxItems).toList();
    final hero = items.first;
    final compact = items.skip(1).toList();

    final width = MediaQuery.sizeOf(context).width;
    final heroRatio = width >= 1024
        ? 3.6
        : width >= 600
        ? 3.2
        : 2.7;
    final compactRatio = width >= 1024
        ? 2.2
        : width >= 600
        ? 1.9
        : 1.55;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'أخبار رائجة', onAction: onSeeMore),

        SizedBox(
          height: 177,
          child: AspectRatio(
            key: const ValueKey('trending-news-hero'),
            aspectRatio: heroRatio,
            child: TrendingNewsCard(
              news: hero,
              variant: TrendingNewsVariant.hero,
            ),
          ),
        ),

        if (compact.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            key: const ValueKey('trending-news-row-2'),
            children: [
              for (var i = 0; i < compact.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: compactRatio,
                    child: TrendingNewsCard(
                      news: compact[i],
                      variant: TrendingNewsVariant.compact,
                    ),
                  ),
                ),
              ],
              // A single compact news keeps the same width as a pair.
              if (compact.length == 1) const Spacer(),
            ],
          ),
        ],
      ],
    );
  }
}

enum TrendingNewsVariant { hero, compact }

/// A news poster with an image and a bottom text overlay.
class TrendingNewsCard extends StatelessWidget {
  const TrendingNewsCard({
    super.key,
    required this.news,
    this.variant = TrendingNewsVariant.hero,
  });

  final News news;
  final TrendingNewsVariant variant;

  bool get _isHero => variant == TrendingNewsVariant.hero;

  @override
  Widget build(BuildContext context) {
    return NewsCard(news: news, aspectRatio: _isHero ? 16 / 9 : 4 / 3);
  }
}

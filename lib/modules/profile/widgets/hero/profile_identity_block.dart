import 'package:flutter/material.dart';

import '../../../../core/values/level_assets.dart';

/// How [ProfileIdentityBlock] arranges the avatar and the text block.
enum ProfileIdentityLayout {
  /// Avatar on its own row with the friends shortcut, text underneath
  /// (mobile hero).
  stacked,

  /// Avatar beside the text block, friends shortcut at the end (desktop).
  inline,
}

/// Avatar + name + handle + rank + bio + friends shortcut.
///
/// Rendered on top of the cover, so every text colour is explicitly white for
/// contrast and the layout follows the ambient text direction (RTL).
class ProfileIdentityBlock extends StatelessWidget {
  const ProfileIdentityBlock({
    super.key,
    required this.avatar,
    required this.name,
    required this.userName,
    this.bio,
    this.isVerified = false,
    this.level,
    this.rankLabel,
    this.friendsCount,
    this.onFriendsTap,
    this.friendsLabel = 'الأصدقاء',
    this.friendCountLabel = 'صديق',
    this.quickActions = const [],
    this.trailing,
    this.layout = ProfileIdentityLayout.stacked,
    this.showBio = true,
  });

  final Widget avatar;
  final String name;
  final String userName;
  final String? bio;
  final bool isVerified;

  /// Set to `false` when the hero renders the bio in a dedicated card
  /// (avoids showing it twice).
  final bool showBio;

  /// 1-based level used for the emoji next to the name.
  final int? level;

  /// Rank chip text, e.g. `BRONZE`.
  final String? rankLabel;

  final int? friendsCount;
  final VoidCallback? onFriendsTap;
  final String friendsLabel;
  final String friendCountLabel;

  final List<Widget> quickActions;

  /// Replaces the friends shortcut (used by the visitor page).
  final Widget? trailing;

  final ProfileIdentityLayout layout;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final shortcut =
        trailing ??
        (onFriendsTap != null || friendsCount != null
            ? _FriendsShortcut(
                count: friendsCount,
                label: friendsLabel,
                countLabel: friendCountLabel,
                onTap: onFriendsTap,
                colorScheme: cs,
              )
            : null);

    if (layout == ProfileIdentityLayout.inline) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          avatar,
          const SizedBox(width: 16),
          Expanded(child: _buildText(cs)),
          if (shortcut != null) ...[const SizedBox(width: 12), shortcut],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [avatar, const Spacer(), if (shortcut != null) shortcut],
        ),
        const SizedBox(height: 10),
        _buildText(cs),
      ],
    );
  }

  Widget _buildText(ColorScheme cs) {
    final hasBio = bio != null && bio!.trim().isNotEmpty;
    final rank = rankLabel?.trim();
    final showRank =
        rank != null && rank.isNotEmpty && rank.toLowerCase() != 'null';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
            if (isVerified) ...[
              const SizedBox(width: 6),
              Icon(Icons.verified_rounded, size: 18, color: cs.primary),
            ],
            if (level != null && level! > 0) ...[
              const SizedBox(width: 6),
              LevelEmoji(level: level!, height: 22),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Flexible(
              child: Text(
                '@$userName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.72),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (showRank) ...[
              const SizedBox(width: 8),
              _RankChip(label: rank, colorScheme: cs),
            ],
          ],
        ),
        if (quickActions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < quickActions.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                quickActions[i],
              ],
            ],
          ),
        ],
        if (hasBio && showBio) ...[
          const SizedBox(height: 8),
          Text(
            bio!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: Colors.white.withOpacity(0.78),
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _RankChip extends StatelessWidget {
  const _RankChip({required this.label, required this.colorScheme});

  final String label;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary.withOpacity(0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: colorScheme.primary.withOpacity(0.45)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: colorScheme.primary,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _FriendsShortcut extends StatelessWidget {
  const _FriendsShortcut({
    required this.count,
    required this.label,
    required this.countLabel,
    required this.onTap,
    required this.colorScheme,
  });

  final int? count;
  final String label;
  final String countLabel;
  final VoidCallback? onTap;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorScheme.primary.withOpacity(0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.people_alt_rounded,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (count != null) ...[
          const SizedBox(height: 4),
          Text(
            '${ProfileStatsLabel.format(count!)} $countLabel',
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }
}

/// Tiny number formatting helper shared by the hero widgets.
class ProfileStatsLabel {
  ProfileStatsLabel._();

  static String format(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return value < 0 ? '-$buffer' : buffer.toString();
  }
}

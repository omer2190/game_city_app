import 'package:flutter/material.dart';

/// Maps a social-media service key / name to a Material icon.
///
/// The project does not ship brand icons, so every platform resolves to a
/// close Material glyph rendered in the theme's colours.
class SocialPlatformIcons {
  SocialPlatformIcons._();

  static IconData iconFor(String? key, {String? name}) {
    final raw = '${key ?? ''} ${name ?? ''}'.toLowerCase();

    bool has(List<String> needles) => needles.any(raw.contains);

    if (has(['facebook', 'fasbook', 'فيسبوك'])) return Icons.facebook;
    if (has(['instagram', 'انستغرام', 'إنستغرام'])) {
      return Icons.camera_alt_rounded;
    }
    if (has(['twitter', 'تويتر', 'x'])) return Icons.alternate_email_rounded;
    if (has(['discord', 'ديسكورد'])) return Icons.forum_rounded;
    if (has(['youtube', 'يوتيوب'])) return Icons.play_circle_fill_rounded;
    if (has(['tiktok', 'تيك توك'])) return Icons.music_note_rounded;
    if (has(['twitch', 'تويتش'])) return Icons.live_tv_rounded;
    if (has(['telegram', 'تلغرام', 'تليجرام'])) return Icons.send_rounded;
    if (has(['whatsapp', 'واتس'])) return Icons.chat_rounded;
    if (has(['snapchat', 'سناب'])) return Icons.chat_bubble_rounded;
    if (has(['steam', 'ستيم'])) return Icons.computer_rounded;
    if (has(['playstation', 'psn', 'ps4', 'ps5', 'بلايستيشن'])) {
      return Icons.videogame_asset_rounded;
    }
    if (has(['xbox', 'إكس بوكس'])) return Icons.sports_esports_rounded;
    if (has(['epic', 'ايبك'])) return Icons.videogame_asset_rounded;

    return Icons.link_rounded;
  }

  /// Turns a stored link / handle into something readable.
  ///
  /// `https://instagram.com/haider` → `@haider`,
  /// `haider` → `@haider`, `@haider` → `@haider`.
  static String displayValue(String? value) {
    var text = value?.trim() ?? '';
    if (text.isEmpty) return '';

    text = text
        .replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')
        .replaceFirst(RegExp(r'^www\.', caseSensitive: false), '');
    text = text.replaceAll(RegExp(r'/+$'), '');

    final segments = text.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length > 1) {
      // Drop the domain, keep the handle (last segment).
      text = segments.last;
    }

    if (text.startsWith('@')) return text;
    return '@$text';
  }
}

import '../../core/values/profile_xp_parser.dart';

/// Aggregated counters shown in the profile hero.
///
/// Every field is nullable: when the backend does not provide a value the UI
/// hides that counter instead of showing a fake zero.
class ProfileStats {
  const ProfileStats({
    this.friendsCount,
    this.messagesCount,
    this.playHours,
    this.xp,
    this.xpTarget,
    this.level,
    this.levelName,
    this.levelArabicName,
  });

  /// Number of accepted friends.
  final int? friendsCount;

  /// Number of chat messages exchanged.
  final int? messagesCount;

  /// Total hours spent playing.
  final double? playHours;

  /// XP earned inside the current level.
  final int? xp;

  /// XP required to reach the next level.
  final int? xpTarget;

  /// 1-based level index (1..8), matching `LevelAssets`.
  final int? level;

  final String? levelName;
  final String? levelArabicName;

  /// Normalized progress for the XP bar, or `null` when unusable.
  XpProgress? get xpProgress {
    final current = xp;
    final target = xpTarget;
    if (current == null || target == null || target <= 0) return null;
    return XpProgress(current: current.clamp(0, target), target: target);
  }

  bool get hasStats =>
      friendsCount != null || messagesCount != null || playHours != null;

  ProfileStats copyWith({
    int? friendsCount,
    int? messagesCount,
    double? playHours,
    int? xp,
    int? xpTarget,
    int? level,
    String? levelName,
    String? levelArabicName,
  }) {
    return ProfileStats(
      friendsCount: friendsCount ?? this.friendsCount,
      messagesCount: messagesCount ?? this.messagesCount,
      playHours: playHours ?? this.playHours,
      xp: xp ?? this.xp,
      xpTarget: xpTarget ?? this.xpTarget,
      level: level ?? this.level,
      levelName: levelName ?? this.levelName,
      levelArabicName: levelArabicName ?? this.levelArabicName,
    );
  }

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      friendsCount: _asInt(json['friendsCount'] ?? json['friends']),
      messagesCount: _asInt(
        json['messagesCount'] ?? json['messages'] ?? json['totalMessages'],
      ),
      playHours: _asDouble(
        json['playHours'] ?? json['hours'] ?? json['totalHours'],
      ),
      xp: _asInt(json['xp'] ?? json['currentXp']),
      xpTarget: _asInt(json['xpTarget'] ?? json['nextLevelXp']),
      level: _asInt(json['level']),
      levelName: json['levelName']?.toString(),
      levelArabicName: json['levelArabicName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'friendsCount': friendsCount,
    'messagesCount': messagesCount,
    'playHours': playHours,
    'xp': xp,
    'xpTarget': xpTarget,
    'level': level,
    'levelName': levelName,
    'levelArabicName': levelArabicName,
  };

  static int? _asInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString());
  }

  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

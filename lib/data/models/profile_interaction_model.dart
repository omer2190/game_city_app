import 'game_model.dart';

/// The user's most recent activity, rendered by the "آخر تفاعل" card.
///
/// Backed by `GET /api/users/:id/last-interaction`. When the endpoint is not
/// available the app falls back to the last chat message (owner only) and
/// hides the section entirely if nothing is found.
class ProfileInteraction {
  const ProfileInteraction({
    this.type,
    this.game,
    this.rating,
    this.userName,
    this.avatarUrl,
    this.createdAt,
    this.text,
  });

  /// `review`, `message`, `status` … free-form; used only for the label.
  final String? type;

  /// Game the interaction belongs to (poster + title).
  final Game? game;

  /// Rating given by the user, when the interaction is a review.
  final double? rating;

  /// Display name of the user the interaction belongs to.
  final String? userName;

  final String? avatarUrl;
  final DateTime? createdAt;
  final String? text;

  bool get hasContent =>
      (text != null && text!.trim().isNotEmpty) ||
      game != null ||
      rating != null;

  factory ProfileInteraction.fromJson(Map<String, dynamic> json) {
    final rawGame = json['game'];
    final rawUser = json['user'];
    final userMap = rawUser is Map
        ? Map<String, dynamic>.from(rawUser)
        : const <String, dynamic>{};

    final images = userMap['userImage'];
    final avatar = json['avatarUrl'] ?? json['avatar'];
    final avatarFromList = images is List && images.isNotEmpty
        ? images.first?.toString()
        : null;

    final firstName = (userMap['firstName'] ?? json['firstName'])?.toString();
    final lastName = (userMap['lastName'] ?? json['lastName'])?.toString();
    final fullName = [
      firstName,
      lastName,
    ].where((e) => e != null && e.isNotEmpty).join(' ');

    return ProfileInteraction(
      type: json['type']?.toString(),
      game: rawGame is Map
          ? Game.fromJson(Map<String, dynamic>.from(rawGame))
          : null,
      rating: _asDouble(json['rating']),
      userName: (json['userName'] ?? (fullName.isEmpty ? null : fullName))
          ?.toString(),
      avatarUrl: (avatar ?? avatarFromList)?.toString(),
      createdAt: _asDate(json['createdAt'] ?? json['date']),
      text: (json['text'] ?? json['content'] ?? json['message'])?.toString(),
    );
  }

  static double? _asDouble(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime? _asDate(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) {
      final millis = value > 1000000000000 ? value : value * 1000;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    final asInt = int.tryParse(value.toString());
    if (asInt != null) {
      final millis = asInt > 1000000000000 ? asInt : asInt * 1000;
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    return DateTime.tryParse(value.toString());
  }
}

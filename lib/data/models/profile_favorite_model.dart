import 'game_model.dart';

/// A game highlighted in the profile "المفضلة" section.
///
/// The backend may return the game inline (`{ game: {...}, liked, completed }`)
/// or as a bare game object, so both shapes are accepted.
class ProfileFavorite {
  const ProfileFavorite({
    required this.game,
    this.liked = false,
    this.completed = false,
    this.inLibrary = false,
  });

  final Game game;

  /// Whether the user marked this game as liked.
  final bool liked;

  /// Whether the user marked this game as completed.
  final bool completed;

  /// Whether the game is part of the user's library / play-now list.
  final bool inLibrary;

  String? get id => game.id;

  factory ProfileFavorite.fromJson(Map<String, dynamic> json) {
    final rawGame = json['game'];
    final gameJson = rawGame is Map ? Map<String, dynamic>.from(rawGame) : json;

    return ProfileFavorite(
      game: Game.fromJson(gameJson),
      liked: json['liked'] == true,
      completed: json['completed'] == true,
      inLibrary:
          json['inLibrary'] == true ||
          json['playNow'] == true ||
          json['inPlayNow'] == true,
    );
  }

  /// Builds a favorite from a known [Game] plus its status flags.
  factory ProfileFavorite.fromGame(
    Game game, {
    bool liked = false,
    bool completed = false,
    bool inLibrary = false,
  }) {
    return ProfileFavorite(
      game: game,
      liked: liked,
      completed: completed,
      inLibrary: inLibrary,
    );
  }

  Map<String, dynamic> toJson() => {
    'game': game.toJson(),
    'liked': liked,
    'completed': completed,
    'inLibrary': inLibrary,
  };
}

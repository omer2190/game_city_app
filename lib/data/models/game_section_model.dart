import 'game_model.dart';

/// قائمة (صف) داخل صفحة مكتبة الألعاب.
///
/// تُبنى من الباك إند عبر `GET /api/games/personalized`، حيث تحدد
/// الداشبورد عنوانها ومحتواها وترتيبها وعدد ألعابها وزر «عرض المزيد».
class GameSection {
  const GameSection({
    required this.id,
    required this.title,
    required this.kind,
    required this.games,
    this.presetKey,
    this.order = 0,
    this.displayLimit = 10,
    this.showSeeAll = true,
    this.seeAllTitle = '',
  });

  final String id;
  final String title;
  final String kind;
  final String? presetKey;
  final int order;
  final int displayLimit;
  final bool showSeeAll;
  final String seeAllTitle;
  final List<Game> games;

  /// عنوان صفحة «عرض المزيد» مع الرجوع لعنوان القائمة عند عدم تحديده.
  String get resolvedSeeAllTitle =>
      seeAllTitle.trim().isNotEmpty ? seeAllTitle.trim() : title;

  bool get hasMoreAction => showSeeAll && (id.isNotEmpty || presetKey != null);

  factory GameSection.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['_id'] ?? '';
    final rawGames = json['games'];

    return GameSection(
      id: rawId.toString(),
      title: (json['title'] ?? '').toString(),
      kind: (json['kind'] ?? 'preset').toString(),
      presetKey: json['presetKey']?.toString(),
      order: _toInt(json['order']),
      displayLimit: _toInt(json['displayLimit'], fallback: 10),
      showSeeAll: json['showSeeAll'] != false,
      seeAllTitle: (json['seeAllTitle'] ?? '').toString(),
      games: rawGames is List
          ? rawGames
                .whereType<Map>()
                .map((item) => Game.fromJson(Map<String, dynamic>.from(item)))
                .toList()
          : const [],
    );
  }

  static int _toInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

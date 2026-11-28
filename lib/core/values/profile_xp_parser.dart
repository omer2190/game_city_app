/// Parses the many shapes the backend uses for `levelProgress` into a
/// normalized XP progress value.
///
/// Supported inputs:
/// * `"30/100"` or `"30 / 100"` — explicit current/target
/// * `"30 100"` or `"30,100"` — same, whitespace/comma separated
/// * `"0.3"` — a 0..1 fraction
/// * `"30"` — a percentage (0..100)
/// * `"250"` — raw XP; the target becomes the next hundred
/// * Arabic-Indic digits (`"٣٠/١٠٠"`) are normalized first
///
/// Anything unparsable returns `null` so callers can hide the bar instead of
/// showing a fake value.
class XpProgress {
  const XpProgress({required this.current, required this.target});

  /// XP earned inside the current level.
  final int current;

  /// XP required to reach the next level.
  final int target;

  /// Whether there is anything meaningful to render.
  bool get isRenderable => target > 0;

  /// Progress in the 0..1 range.
  double get fraction {
    if (target <= 0) return 0;
    return (current / target).clamp(0.0, 1.0);
  }

  @override
  String toString() => 'XpProgress($current/$target)';
}

class ProfileXpParser {
  ProfileXpParser._();

  static const List<String> _arabicDigits = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// Converts Arabic-Indic digits to ASCII digits.
  static String normalizeDigits(String input) {
    var out = input;
    for (var i = 0; i < _arabicDigits.length; i++) {
      out = out.replaceAll(_arabicDigits[i], '$i');
    }
    return out;
  }

  /// Parses [raw] into an [XpProgress], or returns `null` when unusable.
  static XpProgress? parse(Object? raw) {
    if (raw == null) return null;

    var text = normalizeDigits(raw.toString()).trim();
    if (text.isEmpty || text == 'null' || text == 'undefined') return null;

    // Drop currency-ish decorations but keep separators we rely on.
    text = text.replaceAll(RegExp(r'[^0-9.,/\s]'), ' ').trim();
    if (text.isEmpty) return null;

    // Two numbers => current / target.
    final numbers = RegExp(
      r'\d+(?:\.\d+)?',
    ).allMatches(text).map((m) => m.group(0)!).toList();

    if (numbers.length >= 2) {
      final current = _toInt(numbers[0]);
      final target = _toInt(numbers[1]);
      if (current == null || target == null || target <= 0) return null;
      return XpProgress(current: current.clamp(0, target), target: target);
    }

    if (numbers.length == 1) {
      final value = double.tryParse(numbers.first);
      if (value == null || value < 0) return null;

      // A fraction (0..1) or a percentage (1..100).
      if (value <= 1) {
        return XpProgress(current: (value * 100).round(), target: 100);
      }
      if (value <= 100) {
        return XpProgress(current: value.round(), target: 100);
      }

      // Raw XP: assume 100 XP per level.
      const step = 100;
      final target = ((value ~/ step) + 1) * step;
      return XpProgress(current: value.round(), target: target);
    }

    return null;
  }

  /// Builds progress from a raw points counter when no `levelProgress`
  /// string is available.
  static XpProgress? fromPoints(int? points) {
    if (points == null || points < 0) return null;
    const step = 100;
    final current = points % step;
    final target = step;
    return XpProgress(current: current, target: target);
  }

  static int? _toInt(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return null;
    return parsed.round();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/core/values/profile_xp_parser.dart';

void main() {
  group('ProfileXpParser.parse', () {
    test('parses "current/target"', () {
      final progress = ProfileXpParser.parse('30/100');
      expect(progress, isNotNull);
      expect(progress!.current, 30);
      expect(progress.target, 100);
      expect(progress.fraction, closeTo(0.3, 0.0001));
    });

    test('parses "current / target" with spaces', () {
      final progress = ProfileXpParser.parse(' 30 / 250 ');
      expect(progress!.current, 30);
      expect(progress.target, 250);
    });

    test('parses whitespace separated numbers', () {
      final progress = ProfileXpParser.parse('12 40');
      expect(progress!.current, 12);
      expect(progress.target, 40);
    });

    test('treats a value <= 1 as a fraction', () {
      final progress = ProfileXpParser.parse('0.45');
      expect(progress!.current, 45);
      expect(progress.target, 100);
    });

    test('treats a value <= 100 as a percentage', () {
      final progress = ProfileXpParser.parse('72');
      expect(progress!.current, 72);
      expect(progress.target, 100);
    });

    test('rolls raw XP into the next hundred', () {
      final progress = ProfileXpParser.parse('250');
      expect(progress!.current, 250);
      expect(progress.target, 300);
    });

    test('normalizes Arabic-Indic digits', () {
      final progress = ProfileXpParser.parse('٣٠/١٠٠');
      expect(progress!.current, 30);
      expect(progress.target, 100);
    });

    test('clamps current to the target', () {
      final progress = ProfileXpParser.parse('150/100');
      expect(progress!.current, 100);
      expect(progress.fraction, 1.0);
    });

    test('returns null for unusable input', () {
      expect(ProfileXpParser.parse(null), isNull);
      expect(ProfileXpParser.parse(''), isNull);
      expect(ProfileXpParser.parse('null'), isNull);
      expect(ProfileXpParser.parse('undefined'), isNull);
      expect(ProfileXpParser.parse('abc'), isNull);
      expect(ProfileXpParser.parse('10/0'), isNull);
    });
  });

  group('ProfileXpParser.fromPoints', () {
    test('uses the remainder of the current hundred', () {
      final progress = ProfileXpParser.fromPoints(245);
      expect(progress!.current, 45);
      expect(progress.target, 100);
    });

    test('returns null without points', () {
      expect(ProfileXpParser.fromPoints(null), isNull);
      expect(ProfileXpParser.fromPoints(-1), isNull);
    });
  });
}

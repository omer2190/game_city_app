import 'package:flutter_test/flutter_test.dart';
import 'package:game_city_app/modules/online_search/controllers/game_picker_controller.dart';

void main() {
  group('GamePickerSource', () {
    test('exposes exactly the three user lists plus the full library', () {
      expect(GamePickerSource.values, [
        GamePickerSource.myGames,
        GamePickerSource.library,
        GamePickerSource.wishlist,
        GamePickerSource.liked,
        GamePickerSource.completed,
      ]);
    });

    test('uses the canonical Arabic list names', () {
      expect(GamePickerSource.wishlist.label, 'قائمة الأمنيات');
      expect(GamePickerSource.liked.label, 'المفضلة');
      expect(GamePickerSource.completed.label, 'أكملتها');
    });

    test('never shows the retired list names in empty states', () {
      for (final source in GamePickerSource.values) {
        expect(source.emptyMessage.contains('العب الآن'), isFalse);
        expect(source.emptyMessage.contains('أحببتها'), isFalse);
        expect(source.emptyMessage.contains('المكتملة'), isFalse);
      }
    });
  });
}

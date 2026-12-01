import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/app/data/models/events/festival_framework.dart';

void main() {
  group('FestivalFramework Tests', () {
    test('Should have major festivals defined', () {
      expect(FestivalFramework.majorFestivals.isNotEmpty, true);
      expect(FestivalFramework.majorFestivals.any((f) => f.name == 'Janmashtami'), true);
    });

    test('Should have correct category for all festivals', () {
      for (var festival in FestivalFramework.majorFestivals) {
        expect(festival.categoryId, 'festivals');
      }
    });
  });
}

import 'package:flutter_test/flutter_test.dart';

import 'package:fitnesstracker/domain/services/achievements_service.dart';

void main() {
  group('AchievementsService.currentStreakFromDates', () {
    test('returns 0 for empty list', () {
      expect(AchievementsService.currentStreakFromDates([]), 0);
    });

    test('returns streak from last consecutive dates', () {
      final List<String> dates = [
        '2024-01-01',
        '2024-01-03',
        '2024-01-04',
        '2024-01-05',
      ];
      expect(AchievementsService.currentStreakFromDates(dates), 3);
    });

    test('breaks streak on gap before last date', () {
      final List<String> dates = [
        '2024-01-01',
        '2024-01-02',
        '2024-01-04',
      ];
      expect(AchievementsService.currentStreakFromDates(dates), 1);
    });
  });
}

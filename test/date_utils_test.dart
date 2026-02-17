import 'package:flutter_test/flutter_test.dart';

import 'package:fitnesstracker/core/utils/date_utils.dart';

void main() {
  test('formatDateKey returns yyyy-MM-dd', () {
    final DateTime date = DateTime(2026, 2, 12);
    expect(formatDateKey(date), '2026-02-12');
  });
}

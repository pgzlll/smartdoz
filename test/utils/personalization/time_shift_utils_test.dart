import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/utils/personalization/time_shift_utils.dart';

void main() {
  test('shifts usage times forward within day bounds', () {
    final result = shiftUsageTimes(['08:00', '20:00'], 15);
    expect(result, ['08:15', '20:15']);
  });

  test('does not go below midnight', () {
    final result = shiftUsageTimes(['00:10'], -30);
    expect(result, ['00:00']);
  });
}

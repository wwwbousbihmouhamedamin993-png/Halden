import 'package:flutter_test/flutter_test.dart';
import 'package:halden/features/training/domain/check_in.dart';

void main() {
  test('scores each area from its own two questions', () {
    final result = CheckInScoring.score({
      CheckInQuestion.calmDelay: 4,
      CheckInQuestion.releaseTension: 4,
      CheckInQuestion.firmness: 2,
      CheckInQuestion.holdContractions: 3,
    });
    expect(result.control, 80);
    expect(result.strength, 50);
  });

  test('never reads as 0 or 100', () {
    final low = CheckInScoring.score({for (final q in CheckInQuestion.values) q: 1});
    final high = CheckInScoring.score({for (final q in CheckInQuestion.values) q: 5});
    expect((low.control, low.strength), (25, 25));
    expect((high.control, high.strength), (98, 98));
  });

  test('unanswered questions count as neutral', () {
    expect(CheckInScoring.score({}).control, 60);
  });
}

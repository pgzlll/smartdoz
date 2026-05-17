import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/repositories/analytics_repository.dart';
import 'package:smartdoz/domain/usecases/analytics/get_adherence_metrics_use_case.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  _FakeAnalyticsRepository(this.metrics);

  final AdherenceMetrics metrics;

  @override
  Future<AdherenceMetrics> getAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    return metrics;
  }

  @override
  Future<void> mirrorDailyRollups({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {}

  @override
  Stream<AdherenceMetrics> watchAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async* {
    yield metrics;
  }
}

void main() {
  test('returns one-shot adherence metrics from repository', () async {
    final expected = AdherenceMetrics(
      rangeStart: DateTime(2026, 1, 1),
      rangeEnd: DateTime(2026, 1, 7),
      plannedCount: 10,
      takenCount: 7,
      skippedCount: 1,
      missedCount: 2,
      snoozedEventCount: 3,
      totalSnoozeActions: 4,
    );
    final repo = _FakeAnalyticsRepository(expected);
    final useCase = GetAdherenceMetricsUseCase(repo);

    final result = await useCase(
      uid: 'u1',
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 7),
    );

    expect(result.plannedCount, 10);
    expect(result.takenCount, 7);
    expect(result.missedCount, 2);
    expect(result.adherenceRate, closeTo(0.7, 0.0001));
  });
}

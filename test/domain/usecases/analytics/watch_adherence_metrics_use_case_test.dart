import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/repositories/analytics_repository.dart';
import 'package:smartdoz/domain/usecases/analytics/watch_adherence_metrics_use_case.dart';

class _WatchFakeAnalyticsRepository implements AnalyticsRepository {
  _WatchFakeAnalyticsRepository(this.metrics);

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
  test('streams adherence metrics from repository', () async {
    final expected = AdherenceMetrics(
      rangeStart: DateTime(2026, 1, 1),
      rangeEnd: DateTime(2026, 1, 7),
      plannedCount: 20,
      takenCount: 16,
      skippedCount: 1,
      missedCount: 3,
      snoozedEventCount: 5,
      totalSnoozeActions: 6,
    );
    final repo = _WatchFakeAnalyticsRepository(expected);
    final useCase = WatchAdherenceMetricsUseCase(repo);

    final result = await useCase(
      uid: 'u1',
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 7),
    ).first;

    expect(result.plannedCount, 20);
    expect(result.takenCount, 16);
    expect(result.skippedCount, 1);
    expect(result.adherenceRate, closeTo(0.8, 0.0001));
  });
}

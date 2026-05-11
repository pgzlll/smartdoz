import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/repositories/analytics_repository.dart';
import 'package:smartdoz/domain/usecases/analytics/mirror_daily_rollups_use_case.dart';
import 'package:smartdoz/domain/usecases/analytics/watch_adherence_metrics_use_case.dart';
import 'package:smartdoz/presentation/analytics/bloc/analytics_cubit.dart';
import 'package:smartdoz/services/analytics/analytics_filter_store.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  _FakeAnalyticsRepository(this.metrics);
  final AdherenceMetrics metrics;

  @override
  Future<AdherenceMetrics> getAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async => metrics;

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

class _MemoryFilterStore implements AnalyticsFilterStore {
  int? stored;

  @override
  Future<int?> readSelectedDays() async => stored;

  @override
  Future<void> saveSelectedDays(int days) async {
    stored = days;
  }
}

void main() {
  test('initialize reads stored days and updates selectedDays', () async {
    final repo = _FakeAnalyticsRepository(
      AdherenceMetrics(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 1, 7),
        plannedCount: 1,
        takenCount: 1,
        skippedCount: 0,
        missedCount: 0,
        snoozedEventCount: 0,
        totalSnoozeActions: 0,
      ),
    );
    final store = _MemoryFilterStore()..stored = 30;
    final cubit = AnalyticsCubit(
      watchAdherence: WatchAdherenceMetricsUseCase(repo),
      mirrorDailyRollups: MirrorDailyRollupsUseCase(repo),
      filterStore: store,
    );

    await cubit.initialize(uid: 'u1');

    expect(cubit.selectedDays, 30);
    await cubit.close();
  });
}

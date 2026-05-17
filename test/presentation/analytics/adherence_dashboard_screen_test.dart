import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/repositories/analytics_repository.dart';
import 'package:smartdoz/domain/usecases/analytics/mirror_daily_rollups_use_case.dart';
import 'package:smartdoz/domain/usecases/analytics/watch_adherence_metrics_use_case.dart';
import 'package:smartdoz/presentation/analytics/adherence_dashboard_screen.dart';
import 'package:smartdoz/presentation/analytics/bloc/analytics_cubit.dart';
import 'package:smartdoz/services/analytics/analytics_filter_store.dart';

class _FakeAnalyticsRepository implements AnalyticsRepository {
  @override
  Future<AdherenceMetrics> getAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    throw UnimplementedError();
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
    yield AdherenceMetrics(
      rangeStart: from,
      rangeEnd: to,
      plannedCount: 10,
      takenCount: 8,
      skippedCount: 1,
      missedCount: 1,
      snoozedEventCount: 2,
      totalSnoozeActions: 3,
    );
  }
}

class _FakeAnalyticsFilterStore implements AnalyticsFilterStore {
  int? value;

  @override
  Future<int?> readSelectedDays() async => value;

  @override
  Future<void> saveSelectedDays(int days) async {
    value = days;
  }
}

void main() {
  testWidgets('renders analytics metrics and hero card', (tester) async {
    final repo = _FakeAnalyticsRepository();
    final filterStore = _FakeAnalyticsFilterStore();
    final cubit = AnalyticsCubit(
      watchAdherence: WatchAdherenceMetricsUseCase(repo),
      mirrorDailyRollups: MirrorDailyRollupsUseCase(repo),
      filterStore: filterStore,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const AdherenceDashboardScreen(uid: 'u1'),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Uyum Skoru'), findsOneWidget);
    expect(find.text('Planlanan Doz'), findsOneWidget);
    expect(find.text('Doz Sonucu Dağılımı'), findsOneWidget);
    expect(find.textContaining('Kaçırılan'), findsWidgets);
    expect(find.text('7 Gün'), findsOneWidget);
    expect(find.text('14 Gün'), findsOneWidget);
    expect(find.text('30 Gün'), findsOneWidget);
    expect(find.text('80.0%'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/adherence_metrics.dart';
import '../../../domain/usecases/analytics/mirror_daily_rollups_use_case.dart';
import '../../../domain/usecases/analytics/watch_adherence_metrics_use_case.dart';
import '../../../services/analytics/analytics_filter_store.dart';

sealed class AnalyticsState {
  const AnalyticsState();
}

class AnalyticsInitial extends AnalyticsState {
  const AnalyticsInitial();
}

class AnalyticsLoading extends AnalyticsState {
  const AnalyticsLoading();
}

class AnalyticsLoaded extends AnalyticsState {
  const AnalyticsLoaded(this.metrics);
  final AdherenceMetrics metrics;
}

class AnalyticsError extends AnalyticsState {
  const AnalyticsError(this.message);
  final String message;
}

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({
    required WatchAdherenceMetricsUseCase watchAdherence,
    required MirrorDailyRollupsUseCase mirrorDailyRollups,
    required AnalyticsFilterStore filterStore,
  })
      : _watchAdherence = watchAdherence,
        _mirrorDailyRollups = mirrorDailyRollups,
        _filterStore = filterStore,
        super(const AnalyticsInitial());

  final WatchAdherenceMetricsUseCase _watchAdherence;
  final MirrorDailyRollupsUseCase _mirrorDailyRollups;
  final AnalyticsFilterStore _filterStore;
  StreamSubscription<AdherenceMetrics>? _subscription;
  int _selectedDays = 7;

  int get selectedDays => _selectedDays;

  Future<void> initialize({required String uid}) async {
    final stored = await _filterStore.readSelectedDays();
    final days = switch (stored) {
      14 => 14,
      30 => 30,
      _ => 7,
    };
    await watchForLastDays(uid: uid, days: days, persistSelection: false);
  }

  Future<void> watchForLastDays({
    required String uid,
    int days = 7,
    bool persistSelection = true,
  }) async {
    _selectedDays = days;
    if (persistSelection) {
      await _filterStore.saveSelectedDays(days);
    }
    emit(const AnalyticsLoading());
    await _subscription?.cancel();

    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1));

    _subscription = _watchAdherence(uid: uid, from: from, to: now).listen(
      (metrics) => emit(AnalyticsLoaded(metrics)),
      onError: (e) => emit(AnalyticsError(e.toString())),
    );

    // Optional Spark mirror for long-range performance.
    unawaited(
      _mirrorDailyRollups(uid: uid, from: from, to: now),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

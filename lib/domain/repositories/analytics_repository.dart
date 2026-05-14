import '../entities/adherence_metrics.dart';

abstract interface class AnalyticsRepository {
  Stream<AdherenceMetrics> watchAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  });

  Future<AdherenceMetrics> getAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  });

  Future<void> mirrorDailyRollups({
    required String uid,
    required DateTime from,
    required DateTime to,
  });
}

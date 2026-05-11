import '../../entities/adherence_metrics.dart';
import '../../repositories/analytics_repository.dart';

class WatchAdherenceMetricsUseCase {
  const WatchAdherenceMetricsUseCase(this._repository);

  final AnalyticsRepository _repository;

  Stream<AdherenceMetrics> call({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _repository.watchAdherenceMetrics(uid: uid, from: from, to: to);
  }
}

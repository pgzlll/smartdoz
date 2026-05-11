import '../../entities/adherence_metrics.dart';
import '../../repositories/analytics_repository.dart';

class GetAdherenceMetricsUseCase {
  const GetAdherenceMetricsUseCase(this._repository);

  final AnalyticsRepository _repository;

  Future<AdherenceMetrics> call({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _repository.getAdherenceMetrics(uid: uid, from: from, to: to);
  }
}

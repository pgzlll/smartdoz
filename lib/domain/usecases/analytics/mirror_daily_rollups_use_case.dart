import '../../repositories/analytics_repository.dart';

class MirrorDailyRollupsUseCase {
  const MirrorDailyRollupsUseCase(this._repository);

  final AnalyticsRepository _repository;

  Future<void> call({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) {
    return _repository.mirrorDailyRollups(uid: uid, from: from, to: to);
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/repositories/analytics_repository.dart';
import 'package:smartdoz/domain/usecases/analytics/mirror_daily_rollups_use_case.dart';

class _MirrorFakeAnalyticsRepository implements AnalyticsRepository {
  bool called = false;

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
  }) async {
    called = true;
  }

  @override
  Stream<AdherenceMetrics> watchAdherenceMetrics({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async* {
    throw UnimplementedError();
  }
}

void main() {
  test('triggers repository daily rollup mirroring', () async {
    final repo = _MirrorFakeAnalyticsRepository();
    final useCase = MirrorDailyRollupsUseCase(repo);

    await useCase(
      uid: 'u1',
      from: DateTime(2026, 1, 1),
      to: DateTime(2026, 1, 7),
    );

    expect(repo.called, isTrue);
  });
}

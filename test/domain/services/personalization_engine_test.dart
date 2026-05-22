import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoz/domain/entities/adherence_metrics.dart';
import 'package:smartdoz/domain/entities/medication_behavior_stats.dart';
import 'package:smartdoz/domain/entities/personalization_params.dart';
import 'package:smartdoz/domain/services/personalization_engine.dart';

void main() {
  const engine = PersonalizationEngine();

  test('suggests time shift when snooze rate is high', () {
    final result = engine.evaluate(
      uid: 'u1',
      overallMetrics: AdherenceMetrics(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 1, 14),
        plannedCount: 20,
        takenCount: 12,
        skippedCount: 1,
        missedCount: 4,
        snoozedEventCount: 5,
        totalSnoozeActions: 10,
      ),
      perMedStats: [
        const MedicationBehaviorStats(
          medId: 'med1',
          plannedCount: 10,
          missedCount: 2,
          takenCount: 6,
          totalSnoozeActions: 20,
          lateAckCount: 1,
        ),
      ],
    );

    expect(result.suggestedTimeShifts['med1'], isNotNull);
  });

  test('does not suggest time shift when already applied', () {
    final existing = PersonalizationParams(
      uid: 'u1',
      appliedTimeShifts: const {'med1': 15},
      lastUpdated: DateTime.now(),
    );

    final result = engine.evaluate(
      uid: 'u1',
      overallMetrics: AdherenceMetrics(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 1, 14),
        plannedCount: 20,
        takenCount: 12,
        skippedCount: 1,
        missedCount: 4,
        snoozedEventCount: 5,
        totalSnoozeActions: 10,
      ),
      perMedStats: [
        const MedicationBehaviorStats(
          medId: 'med1',
          plannedCount: 10,
          missedCount: 2,
          takenCount: 6,
          totalSnoozeActions: 20,
          lateAckCount: 1,
        ),
      ],
      existing: existing,
    );

    expect(result.suggestedTimeShifts.containsKey('med1'), isFalse);
  });

  test('suggests secondary reminder when miss rate is high', () {
    final result = engine.evaluate(
      uid: 'u1',
      overallMetrics: AdherenceMetrics(
        rangeStart: DateTime(2026, 1, 1),
        rangeEnd: DateTime(2026, 1, 14),
        plannedCount: 20,
        takenCount: 8,
        skippedCount: 0,
        missedCount: 8,
        snoozedEventCount: 0,
        totalSnoozeActions: 0,
      ),
      perMedStats: [
        const MedicationBehaviorStats(
          medId: 'med2',
          plannedCount: 8,
          missedCount: 4,
          takenCount: 2,
          totalSnoozeActions: 0,
          lateAckCount: 0,
        ),
      ],
    );

    expect(result.secondaryReminderSuggestions['med2'], isTrue);
  });
}

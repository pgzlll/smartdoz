import '../../domain/entities/medication_behavior_stats.dart';
import '../../domain/entities/personalization_params.dart';
import '../../domain/repositories/personalization_repository.dart';
import '../datasources/remote/firestore_personalization_datasource.dart';
import '../models/personalization_params_model.dart';

class PersonalizationRepositoryImpl implements PersonalizationRepository {
  PersonalizationRepositoryImpl({
    required FirestorePersonalizationDatasource datasource,
  }) : _datasource = datasource;

  final FirestorePersonalizationDatasource _datasource;

  static const _lateAckGrace = Duration(minutes: 15);

  @override
  Stream<PersonalizationParams?> watchParams(String uid) {
    return _datasource.watchParams(uid).map((m) => m?.toEntity());
  }

  @override
  Future<PersonalizationParams?> getParams(String uid) async {
    final model = await _datasource.getParams(uid);
    return model?.toEntity();
  }

  @override
  Future<void> upsertSuggestions({
    required PersonalizationParams params,
  }) async {
    await _datasource.setParams(
      PersonalizationParamsModel(
        uid: params.uid,
        suggestedTimeShifts: params.suggestedTimeShifts,
        secondaryReminderSuggestions: params.secondaryReminderSuggestions,
        voiceReadoutSuggestions: params.voiceReadoutSuggestions,
        appliedTimeShifts: params.appliedTimeShifts,
        appliedSecondaryReminders: params.appliedSecondaryReminders,
        appliedVoiceReadout: params.appliedVoiceReadout,
        dismissedSuggestions: params.dismissedSuggestions,
        escalationSettings: params.escalationSettings,
        lastEvaluatedAt: params.lastEvaluatedAt,
        lastUpdated: params.lastUpdated,
      ),
    );
  }

  @override
  Future<void> applyTimeShift({
    required String uid,
    required String medId,
    required int shiftMinutes,
  }) async {
    final existing = await _datasource.getParams(uid);
    final applied = Map<String, int>.from(existing?.appliedTimeShifts ?? {});
    applied[medId] = shiftMinutes;
    final suggested =
        Map<String, int>.from(existing?.suggestedTimeShifts ?? {});
    suggested.remove(medId);

    await _datasource.updateAppliedFields(
      uid: uid,
      fields: {
        'appliedTimeShifts': applied,
        'suggestedTimeShifts': suggested,
      },
    );
  }

  @override
  Future<void> applySecondaryReminder({
    required String uid,
    required String medId,
  }) async {
    await _datasource.setScheduleSecondaryReminder(
      uid: uid,
      medId: medId,
      enabled: true,
    );

    final existing = await _datasource.getParams(uid);
    final applied =
        Map<String, bool>.from(existing?.appliedSecondaryReminders ?? {});
    applied[medId] = true;
    final suggested = Map<String, bool>.from(
      existing?.secondaryReminderSuggestions ?? {},
    );
    suggested.remove(medId);

    await _datasource.updateAppliedFields(
      uid: uid,
      fields: {
        'appliedSecondaryReminders': applied,
        'secondaryReminderSuggestions': suggested,
      },
    );
  }

  @override
  Future<void> applyVoiceReadout({
    required String uid,
    required String medId,
  }) async {
    final existing = await _datasource.getParams(uid);
    final applied = Map<String, bool>.from(existing?.appliedVoiceReadout ?? {});
    applied[medId] = true;
    final suggested =
        Map<String, bool>.from(existing?.voiceReadoutSuggestions ?? {});
    suggested.remove(medId);

    await _datasource.updateAppliedFields(
      uid: uid,
      fields: {
        'appliedVoiceReadout': applied,
        'voiceReadoutSuggestions': suggested,
      },
    );
  }

  @override
  Future<void> dismissSuggestion({
    required String uid,
    required String medId,
    required PersonalizationSuggestionKind kind,
  }) async {
    final existing = await _datasource.getParams(uid);
    final dismissed =
        Map<String, List<String>>.from(existing?.dismissedSuggestions ?? {});
    final list = List<String>.from(dismissed[medId] ?? []);
    if (!list.contains(kind.storageKey)) {
      list.add(kind.storageKey);
    }
    dismissed[medId] = list;

    final fields = <String, dynamic>{'dismissedSuggestions': dismissed};
    switch (kind) {
      case PersonalizationSuggestionKind.timeShift:
        final suggested =
            Map<String, int>.from(existing?.suggestedTimeShifts ?? {});
        suggested.remove(medId);
        fields['suggestedTimeShifts'] = suggested;
      case PersonalizationSuggestionKind.secondaryReminder:
        final suggested = Map<String, bool>.from(
          existing?.secondaryReminderSuggestions ?? {},
        );
        suggested.remove(medId);
        fields['secondaryReminderSuggestions'] = suggested;
      case PersonalizationSuggestionKind.voiceReadout:
        final suggested =
            Map<String, bool>.from(existing?.voiceReadoutSuggestions ?? {});
        suggested.remove(medId);
        fields['voiceReadoutSuggestions'] = suggested;
    }

    await _datasource.updateAppliedFields(uid: uid, fields: fields);
  }

  @override
  Future<List<MedicationBehaviorStats>> getMedicationBehaviorStats({
    required String uid,
    required DateTime from,
    required DateTime to,
  }) async {
    final rows = await _datasource.getMedReminderRows(
      uid: uid,
      from: from,
      to: to,
    );

    final byMed = <String, _MedAccumulator>{};
    for (final row in rows) {
      final acc = byMed.putIfAbsent(row.medId, () => _MedAccumulator());
      acc.planned++;
      if (row.status == 'missed') acc.missed++;
      if (row.status == 'acked') acc.taken++;
      acc.snoozeActions += row.snoozeCount;
      if (row.ackedAt != null &&
          row.ackedAt!.isAfter(row.plannedAt.add(_lateAckGrace))) {
        acc.lateAck++;
      }
    }

    return byMed.entries
        .map(
          (e) => MedicationBehaviorStats(
            medId: e.key,
            plannedCount: e.value.planned,
            missedCount: e.value.missed,
            takenCount: e.value.taken,
            totalSnoozeActions: e.value.snoozeActions,
            lateAckCount: e.value.lateAck,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<int> countTrailingMissedReminders({
    required String uid,
    int limit = 20,
  }) =>
      _datasource.countTrailingMissedReminders(uid: uid, limit: limit);

  @override
  Future<Set<String>> getAppliedVoiceReadoutMedIds(String uid) async {
    final params = await getParams(uid);
    return params?.voiceReadoutMedIds ?? {};
  }

  @override
  Stream<Set<String>> watchAppliedVoiceReadoutMedIds(String uid) {
    return watchParams(uid).map((p) => p?.voiceReadoutMedIds ?? {});
  }
}

class _MedAccumulator {
  int planned = 0;
  int missed = 0;
  int taken = 0;
  int snoozeActions = 0;
  int lateAck = 0;
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/personalization_params.dart';

class PersonalizationParamsModel {
  const PersonalizationParamsModel({
    required this.uid,
    this.suggestedTimeShifts = const {},
    this.secondaryReminderSuggestions = const {},
    this.voiceReadoutSuggestions = const {},
    this.appliedTimeShifts = const {},
    this.appliedSecondaryReminders = const {},
    this.appliedVoiceReadout = const {},
    this.dismissedSuggestions = const {},
    this.escalationSettings = const EscalationSettings(),
    this.lastEvaluatedAt,
    required this.lastUpdated,
  });

  final String uid;
  final Map<String, int> suggestedTimeShifts;
  final Map<String, bool> secondaryReminderSuggestions;
  final Map<String, bool> voiceReadoutSuggestions;
  final Map<String, int> appliedTimeShifts;
  final Map<String, bool> appliedSecondaryReminders;
  final Map<String, bool> appliedVoiceReadout;
  final Map<String, List<String>> dismissedSuggestions;
  final EscalationSettings escalationSettings;
  final DateTime? lastEvaluatedAt;
  final DateTime lastUpdated;

  factory PersonalizationParamsModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return PersonalizationParamsModel(
      uid: doc.id,
      suggestedTimeShifts: _intMap(d['suggestedTimeShifts']),
      secondaryReminderSuggestions: _boolMap(d['secondaryReminderSuggestions']),
      voiceReadoutSuggestions: _boolMap(d['voiceReadoutSuggestions']),
      appliedTimeShifts: _intMap(d['appliedTimeShifts']),
      appliedSecondaryReminders: _boolMap(d['appliedSecondaryReminders']),
      appliedVoiceReadout: _boolMap(d['appliedVoiceReadout']),
      dismissedSuggestions: _dismissedMap(d['dismissedSuggestions']),
      escalationSettings: EscalationSettings(
        enabled: d['escalationSettings']?['enabled'] as bool? ?? true,
        consecutiveMissedThreshold:
            (d['escalationSettings']?['consecutiveMissedThreshold'] as num?)
                    ?.toInt() ??
                3,
        lowAdherenceThreshold:
            (d['escalationSettings']?['lowAdherenceThreshold'] as num?)
                    ?.toDouble() ??
                0.5,
        caregiverRef: d['escalationSettings']?['caregiverRef'] as String?,
      ),
      lastEvaluatedAt: d['lastEvaluatedAt'] is Timestamp
          ? (d['lastEvaluatedAt'] as Timestamp).toDate()
          : null,
      lastUpdated: d['lastUpdated'] is Timestamp
          ? (d['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'suggestedTimeShifts': suggestedTimeShifts,
        'secondaryReminderSuggestions': secondaryReminderSuggestions,
        'voiceReadoutSuggestions': voiceReadoutSuggestions,
        'appliedTimeShifts': appliedTimeShifts,
        'appliedSecondaryReminders': appliedSecondaryReminders,
        'appliedVoiceReadout': appliedVoiceReadout,
        'dismissedSuggestions': dismissedSuggestions,
        'escalationSettings': {
          'enabled': escalationSettings.enabled,
          'consecutiveMissedThreshold':
              escalationSettings.consecutiveMissedThreshold,
          'lowAdherenceThreshold': escalationSettings.lowAdherenceThreshold,
          'caregiverRef': escalationSettings.caregiverRef,
        },
        'lastEvaluatedAt': lastEvaluatedAt != null
            ? Timestamp.fromDate(lastEvaluatedAt!)
            : null,
        'lastUpdated': Timestamp.fromDate(lastUpdated),
      };

  PersonalizationParams toEntity() => PersonalizationParams(
        uid: uid,
        suggestedTimeShifts: suggestedTimeShifts,
        secondaryReminderSuggestions: secondaryReminderSuggestions,
        voiceReadoutSuggestions: voiceReadoutSuggestions,
        appliedTimeShifts: appliedTimeShifts,
        appliedSecondaryReminders: appliedSecondaryReminders,
        appliedVoiceReadout: appliedVoiceReadout,
        dismissedSuggestions: dismissedSuggestions,
        escalationSettings: escalationSettings,
        lastEvaluatedAt: lastEvaluatedAt,
        lastUpdated: lastUpdated,
      );

  static Map<String, int> _intMap(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (k, v) => MapEntry(k.toString(), (v as num).toInt()),
    );
  }

  static Map<String, bool> _boolMap(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (k, v) => MapEntry(k.toString(), v == true),
    );
  }

  static Map<String, List<String>> _dismissedMap(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map((k, v) {
      final list = v is List ? v.map((e) => e.toString()).toList() : <String>[];
      return MapEntry(k.toString(), list);
    });
  }
}

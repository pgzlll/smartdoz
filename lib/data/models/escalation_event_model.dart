import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/escalation_event.dart';

class EscalationEventModel {
  const EscalationEventModel({
    required this.id,
    required this.uid,
    required this.triggeredAt,
    required this.reason,
    this.reminderId,
    this.notifiedCaregiverUid,
    this.consecutiveMissed,
    this.adherenceRate,
    this.caregiverNotified = false,
    this.notifiedAt,
    this.resolvedAt,
    this.resolvedBy,
  });

  final String id;
  final String uid;
  final DateTime triggeredAt;
  final EscalationReason reason;
  final String? reminderId;
  final String? notifiedCaregiverUid;
  final int? consecutiveMissed;
  final double? adherenceRate;
  final bool caregiverNotified;
  final DateTime? notifiedAt;
  final DateTime? resolvedAt;
  final EscalationResolvedBy? resolvedBy;

  factory EscalationEventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data()!;
    return EscalationEventModel(
      id: doc.id,
      uid: d['uid'] as String,
      triggeredAt: (d['triggeredAt'] as Timestamp).toDate(),
      reason: _reasonFromString(d['reason'] as String? ?? 'missed_dose'),
      reminderId: d['reminderId'] as String?,
      notifiedCaregiverUid: d['notifiedCaregiverUid'] as String?,
      consecutiveMissed: d['consecutiveMissed'] as int?,
      adherenceRate: (d['adherenceRate'] as num?)?.toDouble(),
      caregiverNotified: d['caregiverNotified'] as bool? ?? false,
      notifiedAt: d['notifiedAt'] != null
          ? (d['notifiedAt'] as Timestamp).toDate()
          : null,
      resolvedAt: d['resolvedAt'] != null
          ? (d['resolvedAt'] as Timestamp).toDate()
          : null,
      resolvedBy: d['resolvedBy'] != null
          ? _resolvedFromString(d['resolvedBy'] as String)
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'triggeredAt': Timestamp.fromDate(triggeredAt),
        'reason': _reasonToString(reason),
        'reminderId': reminderId,
        'notifiedCaregiverUid': notifiedCaregiverUid,
        'consecutiveMissed': consecutiveMissed,
        'adherenceRate': adherenceRate,
        'caregiverNotified': caregiverNotified,
        'notifiedAt':
            notifiedAt != null ? Timestamp.fromDate(notifiedAt!) : null,
        'resolvedAt':
            resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
        'resolvedBy':
            resolvedBy != null ? _resolvedToString(resolvedBy!) : null,
      };

  EscalationEvent toEntity() => EscalationEvent(
        id: id,
        uid: uid,
        triggeredAt: triggeredAt,
        reason: reason,
        reminderId: reminderId,
        notifiedCaregiverUid: notifiedCaregiverUid,
        consecutiveMissed: consecutiveMissed,
        adherenceRate: adherenceRate,
        caregiverNotified: caregiverNotified,
        notifiedAt: notifiedAt,
        resolvedAt: resolvedAt,
        resolvedBy: resolvedBy,
      );

  static EscalationReason _reasonFromString(String s) => switch (s) {
        'consecutive_missed' => EscalationReason.consecutiveMissed,
        'low_adherence' => EscalationReason.lowAdherence,
        'extended_inactivity' => EscalationReason.extendedInactivity,
        _ => EscalationReason.missedDose,
      };

  static String _reasonToString(EscalationReason r) => reasonToStorage(r);

  static String reasonToStorage(EscalationReason r) => switch (r) {
        EscalationReason.missedDose => 'missed_dose',
        EscalationReason.consecutiveMissed => 'consecutive_missed',
        EscalationReason.lowAdherence => 'low_adherence',
        EscalationReason.extendedInactivity => 'extended_inactivity',
      };

  static EscalationResolvedBy _resolvedFromString(String s) =>
      s == 'user' ? EscalationResolvedBy.user : EscalationResolvedBy.system;

  static String _resolvedToString(EscalationResolvedBy r) =>
      r == EscalationResolvedBy.user ? 'user' : 'system';
}

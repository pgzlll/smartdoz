/// Bakıcıya iletilen davranışsal uyarı kaydı (ilaç adı/doz içermez).
class EscalationEvent {
  const EscalationEvent({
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
}

enum EscalationReason {
  missedDose,
  consecutiveMissed,
  lowAdherence,
  extendedInactivity,
}

enum EscalationResolvedBy {
  user,
  system,
}

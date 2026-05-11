enum DoseEventAction {
  taken,
  skipped,
  snoozed,
}

class DoseEvent {
  const DoseEvent({
    required this.id,
    required this.uid,
    required this.medId,
    required this.reminderId,
    required this.action,
    required this.eventAt,
    required this.clientRequestId,
  });

  final String id;
  final String uid;
  final String medId;
  final String reminderId;
  final DoseEventAction action;
  final DateTime eventAt;
  final String clientRequestId;
}

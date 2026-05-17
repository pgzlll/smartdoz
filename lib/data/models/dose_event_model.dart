import '../../domain/entities/dose_event.dart';

class DoseEventModel {
  const DoseEventModel({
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
  final String action;
  final DateTime eventAt;
  final String clientRequestId;

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'medId': medId,
      'reminderId': reminderId,
      'action': action,
      'eventAt': eventAt,
      'clientRequestId': clientRequestId,
    };
  }

  factory DoseEventModel.fromEntity(DoseEvent event) {
    return DoseEventModel(
      id: event.id,
      uid: event.uid,
      medId: event.medId,
      reminderId: event.reminderId,
      action: event.action.name,
      eventAt: event.eventAt,
      clientRequestId: event.clientRequestId,
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/reminder.dart';

class ReminderModel {
  const ReminderModel({
    required this.id,
    required this.uid,
    required this.medId,
    required this.scheduleId,
    required this.medicationName,
    required this.dosage,
    required this.plannedAt,
    this.originalPlannedAt,
    required this.status,
    this.sentAt,
    this.ackedAt,
    this.snoozedUntil,
    required this.snoozeCount,
    this.missedAt,
  });

  final String id;
  final String uid;
  final String medId;
  final String scheduleId;
  final String medicationName;
  final String dosage;
  final DateTime plannedAt;
  final DateTime? originalPlannedAt;
  final String status;
  final DateTime? sentAt;
  final DateTime? ackedAt;
  final DateTime? snoozedUntil;
  final int snoozeCount;
  final DateTime? missedAt;

  factory ReminderModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return ReminderModel(
      id: doc.id,
      uid: d['uid'] as String,
      medId: d['medId'] as String,
      scheduleId: d['scheduleId'] as String,
      medicationName: d['medicationName'] as String? ?? '',
      dosage: d['dosage'] as String? ?? '',
      plannedAt: (d['plannedAt'] as Timestamp).toDate(),
      originalPlannedAt: d['originalPlannedAt'] != null
          ? (d['originalPlannedAt'] as Timestamp).toDate()
          : null,
      status: d['status'] as String? ?? 'pending',
      sentAt: d['sentAt'] != null
          ? (d['sentAt'] as Timestamp).toDate()
          : null,
      ackedAt: d['ackedAt'] != null
          ? (d['ackedAt'] as Timestamp).toDate()
          : null,
      snoozedUntil: d['snoozedUntil'] != null
          ? (d['snoozedUntil'] as Timestamp).toDate()
          : null,
      snoozeCount: (d['snoozeCount'] as num?)?.toInt() ?? 0,
      missedAt: d['missedAt'] != null
          ? (d['missedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'medId': medId,
        'scheduleId': scheduleId,
        'medicationName': medicationName,
        'dosage': dosage,
        'plannedAt': Timestamp.fromDate(plannedAt),
        if (originalPlannedAt != null)
          'originalPlannedAt': Timestamp.fromDate(originalPlannedAt!),
        'status': status,
        'sentAt': sentAt != null ? Timestamp.fromDate(sentAt!) : null,
        'ackedAt': ackedAt != null ? Timestamp.fromDate(ackedAt!) : null,
        'snoozedUntil': snoozedUntil != null
            ? Timestamp.fromDate(snoozedUntil!)
            : null,
        'snoozeCount': snoozeCount,
        'missedAt': missedAt != null ? Timestamp.fromDate(missedAt!) : null,
      };

  Reminder toEntity() => Reminder(
        id: id,
        uid: uid,
        medId: medId,
        scheduleId: scheduleId,
        medicationName: medicationName,
        dosage: dosage,
        plannedAt: plannedAt,
        originalPlannedAt: originalPlannedAt,
        status: _parseStatus(status),
        sentAt: sentAt,
        ackedAt: ackedAt,
        snoozedUntil: snoozedUntil,
        snoozeCount: snoozeCount,
        missedAt: missedAt,
      );

  factory ReminderModel.fromEntity(Reminder r) => ReminderModel(
        id: r.id,
        uid: r.uid,
        medId: r.medId,
        scheduleId: r.scheduleId,
        medicationName: r.medicationName,
        dosage: r.dosage,
        plannedAt: r.plannedAt,
        originalPlannedAt: r.originalPlannedAt,
        status: r.status.name,
        sentAt: r.sentAt,
        ackedAt: r.ackedAt,
        snoozedUntil: r.snoozedUntil,
        snoozeCount: r.snoozeCount,
        missedAt: r.missedAt,
      );

  static ReminderStatus _parseStatus(String s) =>
      ReminderStatus.values.firstWhere(
        (e) => e.name == s,
        orElse: () => ReminderStatus.pending,
      );
}
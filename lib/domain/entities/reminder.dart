import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

@freezed
class Reminder with _$Reminder {
  const factory Reminder({
    required String id,
    required String uid,
    required String medId,
    required String scheduleId,
    required String medicationName,   // denormalized — UI'da sorgu yapmadan gösterim
    required String dosage,           // denormalized
    required DateTime plannedAt,
    /// İlk planlanan doz saati (ertelemeden önce). Takvimde hem kayıt hem yeni saat gösterilir.
    DateTime? originalPlannedAt,
    required ReminderStatus status,
    DateTime? sentAt,
    DateTime? ackedAt,
    DateTime? snoozedUntil,
    @Default(0) int snoozeCount,
    DateTime? missedAt,
  }) = _Reminder;
}

enum ReminderStatus {
  pending,
  notified,
  snoozed,
  acked,
  missed,
}
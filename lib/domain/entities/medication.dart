import 'package:freezed_annotation/freezed_annotation.dart';

part 'medication.freezed.dart';

/// İlaç kaydı — saf Dart entity, hiçbir Firebase/Flutter importu yok.
@freezed
class Medication with _$Medication {
  const factory Medication({
    required String id,
    required String uid,
    required String name,
    required String dosage,
    required String frequency,
    required List<String> usageTimes,   // ["08:00", "20:00"]
    required MedicationDuration duration,
    DateTime? expiryDate,
    required MedicationStock stock,
    required MedicationSource source,
    required DateTime createdAt,
  }) = _Medication;
}

@freezed
class MedicationDuration with _$MedicationDuration {
  const factory MedicationDuration({
    required DateTime startDate,
    DateTime? endDate,                  // null = süresiz
  }) = _MedicationDuration;
}

@freezed
class MedicationStock with _$MedicationStock {
  const factory MedicationStock({
    required int initial,
    required int perDose,
    required int current,
    required int minThreshold,
    required DateTime lastUpdated,
  }) = _MedicationStock;
}

enum MedicationSource { manual, ocr }
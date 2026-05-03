import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/medication.dart';

class MedicationModel {
  const MedicationModel({
    required this.id,
    required this.uid,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.usageTimes,
    required this.duration,
    this.expiryDate,
    required this.stock,
    required this.source,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String name;
  final String dosage;
  final String frequency;
  final List<String> usageTimes;
  final MedicationDurationModel duration;
  final DateTime? expiryDate;
  final MedicationStockModel stock;
  final String source;
  final DateTime createdAt;

  // ── Firestore → Model ──────────────────────────────────────────────────────

  factory MedicationModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return MedicationModel(
      id: doc.id,
      uid: d['uid'] as String,
      name: d['name'] as String,
      dosage: d['dosage'] as String,
      frequency: d['frequency'] as String,
      usageTimes: List<String>.from(d['usageTimes'] as List),
      duration: MedicationDurationModel.fromMap(
          d['duration'] as Map<String, dynamic>),
      expiryDate: d['expiryDate'] != null
          ? (d['expiryDate'] as Timestamp).toDate()
          : null,
      stock:
          MedicationStockModel.fromMap(d['stock'] as Map<String, dynamic>),
      source: d['source'] as String? ?? 'manual',
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  // ── Model → Firestore ──────────────────────────────────────────────────────

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'name': name,
        'dosage': dosage,
        'frequency': frequency,
        'usageTimes': usageTimes,
        'duration': duration.toMap(),
        'expiryDate':
            expiryDate != null ? Timestamp.fromDate(expiryDate!) : null,
        'stock': stock.toMap(),
        'source': source,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  // ── Model → Entity ─────────────────────────────────────────────────────────

  Medication toEntity() => Medication(
        id: id,
        uid: uid,
        name: name,
        dosage: dosage,
        frequency: frequency,
        usageTimes: usageTimes,
        duration: duration.toEntity(),
        expiryDate: expiryDate,
        stock: stock.toEntity(),
        source: source == 'ocr' ? MedicationSource.ocr : MedicationSource.manual,
        createdAt: createdAt,
      );

  // ── Entity → Model ─────────────────────────────────────────────────────────

  factory MedicationModel.fromEntity(Medication e) => MedicationModel(
        id: e.id,
        uid: e.uid,
        name: e.name,
        dosage: e.dosage,
        frequency: e.frequency,
        usageTimes: e.usageTimes,
        duration: MedicationDurationModel.fromEntity(e.duration),
        expiryDate: e.expiryDate,
        stock: MedicationStockModel.fromEntity(e.stock),
        source: e.source.name,
        createdAt: e.createdAt,
      );
}

class MedicationDurationModel {
  const MedicationDurationModel({required this.startDate, this.endDate});
  final DateTime startDate;
  final DateTime? endDate;

  factory MedicationDurationModel.fromMap(Map<String, dynamic> map) =>
      MedicationDurationModel(
        startDate: (map['startDate'] as Timestamp).toDate(),
        endDate: map['endDate'] != null
            ? (map['endDate'] as Timestamp).toDate()
            : null,
      );

  Map<String, dynamic> toMap() => {
        'startDate': Timestamp.fromDate(startDate),
        'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      };

  MedicationDuration toEntity() =>
      MedicationDuration(startDate: startDate, endDate: endDate);

  factory MedicationDurationModel.fromEntity(MedicationDuration e) =>
      MedicationDurationModel(startDate: e.startDate, endDate: e.endDate);
}

class MedicationStockModel {
  const MedicationStockModel({
    required this.initial,
    required this.perDose,
    required this.current,
    required this.minThreshold,
    required this.lastUpdated,
  });

  final int initial;
  final int perDose;
  final int current;
  final int minThreshold;
  final DateTime lastUpdated;

  factory MedicationStockModel.fromMap(Map<String, dynamic> map) =>
      MedicationStockModel(
        initial: (map['initial'] as num).toInt(),
        perDose: (map['perDose'] as num).toInt(),
        current: (map['current'] as num).toInt(),
        minThreshold: (map['minThreshold'] as num).toInt(),
        // serverTimestamp() pending anında null gelebilir — fallback DateTime.now()
        lastUpdated: map['lastUpdated'] != null
            ? (map['lastUpdated'] as Timestamp).toDate()
            : DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'initial': initial,
        'perDose': perDose,
        'current': current,
        'minThreshold': minThreshold,
        'lastUpdated': Timestamp.fromDate(lastUpdated),
      };

  MedicationStock toEntity() => MedicationStock(
        initial: initial,
        perDose: perDose,
        current: current,
        minThreshold: minThreshold,
        lastUpdated: lastUpdated,
      );

  factory MedicationStockModel.fromEntity(MedicationStock e) =>
      MedicationStockModel(
        initial: e.initial,
        perDose: e.perDose,
        current: e.current,
        minThreshold: e.minThreshold,
        lastUpdated: e.lastUpdated,
      );
}
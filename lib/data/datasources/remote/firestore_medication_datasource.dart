import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';
import '../../models/medication_model.dart';

class FirestoreMedicationDatasource {
  FirestoreMedicationDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _medsRef =>
      _firestore.collection(FirestorePaths.medications);

  CollectionReference<Map<String, dynamic>> get _schedulesRef =>
      _firestore.collection(FirestorePaths.schedules);

  /// Kullanıcının ilaçlarını gerçek zamanlı dinler.
  Stream<List<MedicationModel>> watchMedications(String uid) {
    return _medsRef
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MedicationModel.fromFirestore(d)).toList());
  }

  Future<MedicationModel?> getMedication(String id) async {
    final doc = await _medsRef.doc(id).get();
    if (!doc.exists) return null;
    return MedicationModel.fromFirestore(doc);
  }

  /// İlaç + schedule'ı atomik batch ile yazar.
  Future<MedicationModel> addMedication(MedicationModel model) async {
    final batch = _firestore.batch();

    // medications/ dokümanı
    final medRef = _medsRef.doc();
    final medWithId = MedicationModel(
      id: medRef.id,
      uid: model.uid,
      name: model.name,
      dosage: model.dosage,
      frequency: model.frequency,
      usageTimes: model.usageTimes,
      duration: model.duration,
      expiryDate: model.expiryDate,
      stock: model.stock,
      source: model.source,
      createdAt: model.createdAt,
    );
    batch.set(medRef, medWithId.toFirestore());

    // schedules/ dokümanı — Phase 3'te RRULE ile genişletilecek
    final scheduleRef = _schedulesRef.doc();
    batch.set(scheduleRef, {
      'uid': model.uid,
      'medId': medRef.id,
      'rruleString': _buildRruleString(model.usageTimes),
      'startDate': model.duration.toMap()['startDate'],
      'endDate': model.duration.toMap()['endDate'],
      'generatedUntil': model.duration.toMap()['startDate'],
      'createdAt': model.duration.toMap()['startDate'],
    });

    await batch.commit();
    return medWithId;
  }

  Future<MedicationModel> updateMedication(MedicationModel model) async {
    final batch = _firestore.batch();

    // stock.current ve stock.lastUpdated kasıtlı olarak YAZILMIYOR.
    // Bu alanlar yalnızca DecrementStockUseCase tarafından yönetilir.
    // İlaç düzenleme işlemi stok sayacını asla sıfırlamamalı.
    batch.update(_medsRef.doc(model.id), {
      'name': model.name,
      'dosage': model.dosage,
      'frequency': model.frequency,
      'usageTimes': model.usageTimes,
      'duration': model.duration.toMap(),
      'expiryDate': model.expiryDate != null
          ? Timestamp.fromDate(model.expiryDate!)
          : null,
      'stock.initial': model.stock.initial,
      'stock.perDose': model.stock.perDose,
      'stock.minThreshold': model.stock.minThreshold,
      'source': model.source,
    });

    // schedules/ dokümanını da güncelle (uid şart — güvenlik kurallarıyla uyumlu sorgu)
    final schedules = await _schedulesRef
        .where('medId', isEqualTo: model.id)
        .where('uid', isEqualTo: model.uid)
        .get();
    for (final doc in schedules.docs) {
      batch.update(doc.reference, {
        'rruleString': _buildRruleString(model.usageTimes),
        'startDate': model.duration.toMap()['startDate'],
        'endDate': model.duration.toMap()['endDate'],
      });
    }

    await batch.commit();
    return model;
  }

  Future<void> deleteMedication(String id) async {
    final medDoc = await _medsRef.doc(id).get();
    if (!medDoc.exists) return;
    final uid = medDoc.data()!['uid'] as String;

    final batch = _firestore.batch();

    // schedules/ içinde bu ilaca ait kayıtları bul ve sil
    final schedules = await _schedulesRef
        .where('medId', isEqualTo: id)
        .where('uid', isEqualTo: uid)
        .get();
    for (final doc in schedules.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_medsRef.doc(id));
    await batch.commit();
  }

  Future<void> updateStock({
    required String medicationId,
    required int newCurrent,
  }) async {
    await _medsRef.doc(medicationId).update({
      'stock.current': newCurrent < 0 ? 0 : newCurrent,
      'stock.lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// Basit RRULE string oluşturur — Phase 3'te genişletilecek.
  /// Örnek: ["08:00", "20:00"] → "FREQ=DAILY;BYHOUR=8,20;BYMINUTE=0"
  String _buildRruleString(List<String> usageTimes) {
    final hours = usageTimes.map((t) {
      final parts = t.split(':');
      return parts[0];
    }).join(',');
    return 'FREQ=DAILY;BYHOUR=$hours;BYMINUTE=0';
  }
}
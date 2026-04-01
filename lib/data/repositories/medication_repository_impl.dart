import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/medication.dart';
import '../../domain/repositories/medication_repository.dart';
import '../datasources/remote/firestore_medication_datasource.dart';
import '../models/medication_model.dart';

class MedicationRepositoryImpl implements MedicationRepository {
  MedicationRepositoryImpl({
    required FirestoreMedicationDatasource datasource,
    required FirebaseAuth firebaseAuth,
  })  : _datasource = datasource,
        _auth = firebaseAuth;

  final FirestoreMedicationDatasource _datasource;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const MedicationPermissionFailure();
    return uid;
  }

  @override
  Stream<List<Medication>> watchMedications(String uid) {
    return _datasource
        .watchMedications(uid)
        .map((models) => models.map((m) => m.toEntity()).toList())
        .handleError((e) => throw _mapError(e));
  }

  @override
  Future<Medication?> getMedication(String medicationId) async {
    try {
      final model = await _datasource.getMedication(medicationId);
      return model?.toEntity();
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<Medication> addMedication(Medication medication) async {
    try {
      final model = MedicationModel.fromEntity(
        medication.copyWith(uid: _uid),
      );
      final saved = await _datasource.addMedication(model);
      return saved.toEntity();
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<Medication> updateMedication(Medication medication) async {
    try {
      final model = MedicationModel.fromEntity(medication);
      final updated = await _datasource.updateMedication(model);
      return updated.toEntity();
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> deleteMedication(String medicationId) async {
    try {
      await _datasource.deleteMedication(medicationId);
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> updateStock({
    required String medicationId,
    required int newCurrent,
  }) async {
    try {
      await _datasource.updateStock(
        medicationId: medicationId,
        newCurrent: newCurrent,
      );
    } catch (e) {
      throw _mapError(e);
    }
  }

  MedicationFailure _mapError(Object e) {
    if (e is MedicationFailure) return e;
    if (e is FirebaseException) {
      return switch (e.code) {
        'not-found' => const MedicationNotFoundFailure(),
        'permission-denied' => const MedicationPermissionFailure(),
        'unavailable' => const MedicationNetworkFailure(),
        _ => UnknownMedicationFailure(e.message ?? e.code),
      };
    }
    return UnknownMedicationFailure(e.toString());
  }
}
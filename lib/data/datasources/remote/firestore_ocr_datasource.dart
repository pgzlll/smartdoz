import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

import '../../../domain/entities/ocr_result.dart';
import '../../../domain/repositories/ocr_repository.dart';
import '../../../utils/constants/firestore_paths.dart';

/// CLAUDE.md Rule 1: Bu datasource yalnızca ocrJobs ve ocrResults belgelerini
/// okur/oluşturur. Hiçbir zaman medications/ koleksiyonuna yazmaz.
class FirestoreOcrDatasource implements OcrRepository {
  FirestoreOcrDatasource({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  })  : _firestore = firestore,
        _storage = storage;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  // ── submitJob ───────────────────────────────────────────────────────────────

  @override
  Future<OcrJob> submitJob({
    required String uid,
    required String localImagePath,
  }) async {
    // 1. Firestore'da ocrJobs belgesi oluştur (önce ID al)
    final jobRef = _firestore.collection(FirestorePaths.ocrJobs).doc();
    final jobId = jobRef.id;

    // 2. Resmi Cloud Storage'a yükle: users/{uid}/ocr/{jobId}.jpg
    final storagePath = 'users/$uid/ocr/$jobId.jpg';
    final file = File(localImagePath);
    await _storage.ref(storagePath).putFile(file);

    // 3. Firestore belgesini yaz — Cloud Function bu onWrite'ı dinler
    final now = DateTime.now();
    await jobRef.set({
      'uid': uid,
      'imageStoragePath': storagePath,
      'status': 'queued',
      'errorMessage': null,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });

    return OcrJob(
      id: jobId,
      uid: uid,
      imageStoragePath: storagePath,
      status: OcrJobStatus.queued,
      createdAt: now,
      updatedAt: now,
    );
  }

  // ── watchResult ─────────────────────────────────────────────────────────────

  @override
  Stream<OcrResult?> watchResult(String jobId) {
    return _firestore
        .collection(FirestorePaths.ocrResults)
        .where('jobId', isEqualTo: jobId)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return _docToResult(snap.docs.first);
    });
  }

  // ── getResult ───────────────────────────────────────────────────────────────

  @override
  Future<OcrResult?> getResult(String resultId) async {
    final doc = await _firestore
        .collection(FirestorePaths.ocrResults)
        .doc(resultId)
        .get();
    if (!doc.exists) return null;
    return _docToResult(doc);
  }

  // ── Mapping ─────────────────────────────────────────────────────────────────

  OcrResult _docToResult(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    final extracted = d['extractedFields'] as Map<String, dynamic>? ?? {};
    final fuzzyRaw = d['fuzzyMatches'] as Map<String, dynamic>? ?? {};

    final fuzzyMatches = fuzzyRaw.map((field, candidates) {
      final list = (candidates as List).map((c) {
        return OcrFuzzyCandidate(
          candidate: c['candidate'] as String,
          score: (c['score'] as num).toDouble(),
        );
      }).toList();
      return MapEntry(field, list);
    });

    return OcrResult(
      id: doc.id,
      jobId: d['jobId'] as String,
      uid: d['uid'] as String,
      extractedFields: OcrExtractedFields(
        name: extracted['name'] as String?,
        dosage: extracted['dosage'] as String?,
        frequency: extracted['frequency'] as String?,
        schedule: extracted['schedule'] != null
            ? List<String>.from(extracted['schedule'] as List)
            : null,
      ),
      fuzzyMatches: fuzzyMatches,
      status: _parseStatus(d['status'] as String? ?? ''),
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      confirmedAt: d['confirmedAt'] != null
          ? (d['confirmedAt'] as Timestamp).toDate()
          : null,
    );
  }

  OcrResultStatus _parseStatus(String s) {
    switch (s) {
      case 'confirmed':
        return OcrResultStatus.confirmed;
      case 'rejected':
        return OcrResultStatus.rejected;
      default:
        return OcrResultStatus.pendingUserConfirmation;
    }
  }
}

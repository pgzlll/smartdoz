import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../utils/constants/firestore_paths.dart';

class FirestoreCaregiverLinkDatasource {
  FirestoreCaregiverLinkDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  CollectionReference<Map<String, dynamic>> get _linksRef =>
      _firestore.collection(FirestorePaths.caregiverLinks);

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _firestore.collection(FirestorePaths.users).doc(uid);

  /// Bakıcı için 8 karakterlik bağlantı kodu oluşturur veya mevcut olanı döner.
  Future<String> getOrCreateLinkCode(String caregiverUid) async {
    final userSnap = await _userRef(caregiverUid).get();
    final cached = userSnap.data()?['myCaregiverLinkCode'] as String?;
    if (cached != null && cached.isNotEmpty) {
      final linkSnap = await _linksRef.doc(cached.toUpperCase()).get();
      if (linkSnap.exists) return cached.toUpperCase();
    }

    for (var attempt = 0; attempt < 8; attempt++) {
      final code = _generateCode();
      final linkRef = _linksRef.doc(code);
      final existing = await linkRef.get();
      if (existing.exists) continue;

      await linkRef.set({
        'caregiverUid': caregiverUid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await _userRef(caregiverUid).set(
        {'myCaregiverLinkCode': code},
        SetOptions(merge: true),
      );
      return code;
    }

    throw StateError('Bağlantı kodu oluşturulamadı. Lütfen tekrar deneyin.');
  }

  /// Hasta tarafından girilen kod → bakıcı Auth UID.
  Future<String?> resolveCaregiverUid(String linkCode) async {
    final code = linkCode.trim().toUpperCase();
    if (code.length != 8) return null;
    final snap = await _linksRef.doc(code).get();
    if (!snap.exists) return null;
    return snap.data()?['caregiverUid'] as String?;
  }

  String _generateCode() {
    final r = Random.secure();
    return List.generate(
      8,
      (_) => _codeChars[r.nextInt(_codeChars.length)],
    ).join();
  }
}

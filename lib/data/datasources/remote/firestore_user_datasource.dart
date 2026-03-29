import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/user_model.dart';
import '../../../domain/entities/user.dart';
import '../../../utils/constants/firestore_paths.dart';

/// [users/{uid}] koleksiyonu için Firestore okuma/yazma operasyonları.
///
/// Repository dışında hiçbir sınıf bu datasource'u doğrudan çağırmamalıdır.
class FirestoreUserDatasource {
  FirestoreUserDatasource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(FirestorePaths.users);

  /// [uid] ile kullanıcı profilini döner. Belge yoksa [null] döner.
  Future<AppUser?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc).toEntity();
  }

  /// Yeni kullanıcı profili oluşturur. Belge zaten varsa üzerine yazmaz.
  Future<void> createUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(
          user.toFirestore(),
          SetOptions(merge: false), // ilk oluşturmada merge yok
        );
  }

  /// Belirtilen alanları kısmi güncelleme ile yazar.
  Future<void> updateUser({
    required String uid,
    String? displayName,
    NotificationPrefsModel? notificationPrefs,
    CaregiverContactModel? caregiverContact,
  }) async {
    final updates = <String, dynamic>{};

    if (displayName != null) updates['displayName'] = displayName;
    if (notificationPrefs != null) {
      updates['notificationPrefs'] = notificationPrefs.toMap();
    }
    if (caregiverContact != null) {
      updates['caregiverContact'] = caregiverContact.toMap();
    }

    if (updates.isEmpty) return;
    await _usersRef.doc(uid).update(updates);
  }

  /// Kullanıcı profilini gerçek zamanlı dinler.
  Stream<AppUser?> watchUser(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc).toEntity();
    });
  }
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../datasources/remote/firestore_user_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirestoreUserDatasource userDatasource,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _userDatasource = userDatasource;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirestoreUserDatasource _userDatasource;

  // ── Auth State ─────────────────────────────────────────────────────────────

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        final user = await _userDatasource.getUser(firebaseUser.uid);
        if (user != null) return user;
        // Firestore belgesi henüz yazılmamış olabilir (register sırasında
        // authStateChanges, Firestore yazmasından önce tetiklenebilir).
        // Firebase Auth verisinden geçici bir AppUser oluştur.
        return _fallbackUserFrom(firebaseUser);
      } catch (_) {
        // Firestore okuması başarısız olursa (ağ hatası, izin vb.)
        // Firebase Auth kullanıcısı hâlâ oturum açmış → null dönme.
        return _fallbackUserFrom(firebaseUser);
      }
    });
  }

  /// Firebase Auth kullanıcısından temel bir AppUser oluşturur.
  /// Firestore belgesi henüz mevcut olmadığında veya okunamadığında kullanılır.
  AppUser _fallbackUserFrom(User firebaseUser) {
    return AppUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName ?? '',
      notificationPrefs: const NotificationPrefs(),
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _userDatasource.getUser(firebaseUser.uid);
  }

  // ── Kayıt ──────────────────────────────────────────────────────────────────

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user!;

      final newUser = UserModel(
        uid: firebaseUser.uid,
        email: email,
        displayName: displayName,
        notificationPrefs: const NotificationPrefsModel(
          localEnabled: true,
          fcmEnabled: true,
          defaultSnoozeMinutes: 10,
          language: 'tr',
          speechRate: 1.0,
          missedCheckEnabled: true,
          notifyCaregiverOnMissed: true,
          missedGraceMinutes: 30,
        ),
        caregiverContact: null,
        createdAt: DateTime.now(),
      );

      await _userDatasource.createUser(newUser);
      return newUser.toEntity();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on FirebaseException catch (e) {
      // App Check, Firestore yazma hatası ve diğer Firebase hataları
      throw UnknownAuthFailure(e.message ?? 'Firebase hatası: ${e.code}');
    } catch (e) {
      throw UnknownAuthFailure(e.toString());
    }
  }

  // ── Giriş ──────────────────────────────────────────────────────────────────

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      final user = await _userDatasource.getUser(uid);
      if (user == null) throw const UnknownAuthFailure('Kullanıcı profili bulunamadı.');
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on FirebaseException catch (e) {
      throw UnknownAuthFailure(e.message ?? 'Firebase hatası: ${e.code}');
    } on AuthFailure {
      rethrow;
    } catch (e) {
      throw UnknownAuthFailure(e.toString());
    }
  }

  // ── Google Giriş ───────────────────────────────────────────────────────────

  @override
  Future<AppUser> signInWithGoogle() async {
    // macOS / desktop için Google Sign-In yapılandırması mevcut değil
    if (defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      throw const UnknownAuthFailure(
        'Google ile giriş şu anda yalnızca mobil cihazlarda destekleniyor.',
      );
    }
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const SignInCancelledFailure();

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final firebaseUser = userCredential.user!;
      final uid = firebaseUser.uid;

      final existing = await _userDatasource.getUser(uid);
      if (existing != null) return existing;

      final newUser = UserModel(
        uid: uid,
        email: firebaseUser.email ?? googleUser.email,
        displayName: firebaseUser.displayName ?? googleUser.displayName ?? '',
        notificationPrefs: const NotificationPrefsModel(
          localEnabled: true,
          fcmEnabled: true,
          defaultSnoozeMinutes: 10,
          language: 'tr',
          speechRate: 1.0,
          missedCheckEnabled: true,
          notifyCaregiverOnMissed: true,
          missedGraceMinutes: 30,
        ),
        caregiverContact: null,
        createdAt: DateTime.now(),
      );

      await _userDatasource.createUser(newUser);
      return newUser.toEntity();
    } on AuthFailure {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on FirebaseException catch (e) {
      throw UnknownAuthFailure(e.message ?? 'Firebase hatası: ${e.code}');
    } catch (e) {
      throw UnknownAuthFailure(e.toString());
    }
  }

  // ── Çıkış ──────────────────────────────────────────────────────────────────

  @override
  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // ── Profil Güncelleme ──────────────────────────────────────────────────────

  @override
  Future<AppUser> updateUserProfile({
    String? displayName,
    NotificationPrefs? notificationPrefs,
    CaregiverContact? caregiverContact,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw const UnknownAuthFailure('Oturum bulunamadı.');

      await _userDatasource.updateUser(
        uid: uid,
        displayName: displayName,
        notificationPrefs: notificationPrefs != null
            ? NotificationPrefsModel.fromEntity(notificationPrefs)
            : null,
        caregiverContact: caregiverContact != null
            ? CaregiverContactModel.fromEntity(caregiverContact)
            : null,
      );

      final updated = await _userDatasource.getUser(uid);
      return updated!;
    } on AuthFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw UnknownAuthFailure(e.message ?? 'Firebase hatası: ${e.code}');
    } catch (e) {
      throw UnknownAuthFailure(e.toString());
    }
  }

  // ── Şifre Sıfırlama ───────────────────────────────────────────────────────

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseAuthException(e);
    } on FirebaseException catch (e) {
      throw UnknownAuthFailure(e.message ?? 'Firebase hatası: ${e.code}');
    } catch (e) {
      throw UnknownAuthFailure(e.toString());
    }
  }

  // ── Exception Mapper ───────────────────────────────────────────────────────

  AuthFailure _mapFirebaseAuthException(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        const InvalidCredentialsFailure(),
      'email-already-in-use' => const EmailAlreadyInUseFailure(),
      'weak-password' => const WeakPasswordFailure(),
      'network-request-failed' => const NetworkFailure(),
      _ => UnknownAuthFailure(e.message ?? e.code),
    };
  }
}
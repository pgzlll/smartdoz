import '../entities/user.dart';

/// Authentication işlemleri için soyut repository arayüzü.
///
/// Implementasyonu DATA katmanında [AuthRepositoryImpl] sağlar.
/// Bu interface saf Dart'tır — Firebase veya Flutter bağımlılığı yoktur.
///
/// Tüm metodlar [AuthFailure] alt tiplerini [Exception] olarak fırlatabilir;
/// çağıran taraf (use case) bunu [dartz] Either ile sarmalayarak sunar.
abstract interface class AuthRepository {
  /// Mevcut oturum açık kullanıcıyı döner.
  /// Oturum yoksa [null] döner.
  Future<AppUser?> getCurrentUser();

  /// Auth state değişimlerini dinleyen stream.
  /// Login → [AppUser], logout → [null] yayar.
  Stream<AppUser?> get authStateChanges;

  /// E-posta ve şifre ile kayıt olur.
  /// Başarıda Firestore'da [users/{uid}] belgesi oluşturur.
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });

  /// E-posta ve şifre ile giriş yapar.
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Google ile giriş yapar.
  /// İlk girişte Firestore'da [users/{uid}] belgesi oluşturur.
  Future<AppUser> signInWithGoogle();

  /// Oturumu kapatır.
  Future<void> signOut();

  /// Kullanıcı profilini günceller.
  Future<AppUser> updateUserProfile({
    String? displayName,
    NotificationPrefs? notificationPrefs,
    CaregiverContact? caregiverContact,
  });

  /// Şifre sıfırlama e-postası gönderir.
  Future<void> sendPasswordResetEmail({required String email});
}

/// Auth işlemlerinde fırlatılabilecek hata tipleri.
/// Use case katmanı bu exception'ları yakalayıp [Failure] entity'sine dönüştürür.
sealed class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
}

/// Hatalı e-posta / şifre kombinasyonu.
final class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
      : super('E-posta veya şifre hatalı.');
}

/// E-posta adresi zaten kullanımda.
final class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure()
      : super('Bu e-posta adresi zaten kayıtlı.');
}

/// Şifre güvenlik gereksinimlerini karşılamıyor.
final class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure()
      : super('Şifre en az 6 karakter olmalıdır.');
}

/// Ağ bağlantısı yok.
final class NetworkFailure extends AuthFailure {
  const NetworkFailure()
      : super('İnternet bağlantısı bulunamadı.');
}

/// Google Sign-In kullanıcı tarafından iptal edildi.
final class SignInCancelledFailure extends AuthFailure {
  const SignInCancelledFailure()
      : super('Giriş işlemi iptal edildi.');
}

/// Beklenmeyen hata.
final class UnknownAuthFailure extends AuthFailure {
  const UnknownAuthFailure(super.message);
}
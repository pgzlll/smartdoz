part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// Uygulama açılışında auth state stream'ini başlatır.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// E-posta + şifre ile giriş isteği.
final class AuthSignInRequested extends AuthEvent {
  const AuthSignInRequested({required this.email, required this.password});
  final String email;
  final String password;
}

/// Yeni hesap oluşturma isteği.
final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.displayName,
  });
  final String email;
  final String password;
  final String displayName;
}

/// Google ile giriş isteği.
final class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

/// Çıkış isteği.
final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

final class AuthForgotPasswordRequested extends AuthEvent {
  const AuthForgotPasswordRequested(this.email);
  final String email;
}

/// Profil / bildirim tercihleri güncellendiğinde yerel state'i senkronize eder.
final class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated(this.user);
  final AppUser user;
}
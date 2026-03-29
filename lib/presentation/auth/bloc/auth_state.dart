part of 'auth_bloc.dart';

sealed class AuthState {
  const AuthState();
}

/// İlk yüklenme — splash screen bu state'i bekler.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Auth state kontrol ediliyor.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Kullanıcı oturum açmış.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AppUser user;
}

/// Kullanıcı oturum açmamış.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Giriş / kayıt hatası — hata mesajı UI'da gösterilir.
final class AuthFailureState extends AuthState {
  const AuthFailureState(this.message);
  final String message;
}
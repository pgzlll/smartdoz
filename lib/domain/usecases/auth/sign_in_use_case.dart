import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

/// E-posta + şifre ile giriş.
///
/// Tek sorumluluğu: parametreleri doğrula, repository'e ilet, sonucu döndür.
/// Firebase exception'ı görmez — [AuthRepositoryImpl] zaten [AuthFailure]'a dönüştürür.
class SignInUseCase {
  SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
  }) {
    if (email.trim().isEmpty || password.isEmpty) {
      throw const InvalidCredentialsFailure();
    }
    return _repository.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }
}
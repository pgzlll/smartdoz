import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

/// Yeni kullanıcı kaydı.
class RegisterUseCase {
  RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String email,
    required String password,
    required String displayName,
  }) {
    if (displayName.trim().isEmpty) {
      throw const UnknownAuthFailure('İsim boş bırakılamaz.');
    }
    if (password.length < 6) {
      throw const WeakPasswordFailure();
    }
    return _repository.registerWithEmailAndPassword(
      email: email.trim(),
      password: password,
      displayName: displayName.trim(),
    );
  }
}
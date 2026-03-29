import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

/// Auth state stream'ini presentation katmanına açar.
/// BLoC bu stream'i dinleyerek oturum durumunu yönetir.
class GetAuthStateUseCase {
  GetAuthStateUseCase(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges;
}
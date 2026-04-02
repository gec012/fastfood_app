import '../repositories/auth_repository.dart';
import '../entities/usuario.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;
  GetCurrentUserUseCase(this.repository);

  Future<Usuario?> call() async {
    return repository.getCurrentUser();
  }
}

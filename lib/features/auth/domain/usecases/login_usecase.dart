import '../repositories/auth_repository.dart';
import '../entities/usuario.dart';

class LoginUseCase {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  Future<Usuario?> call(String email, String password) async {
    return repository.login(email, password);
  }
}

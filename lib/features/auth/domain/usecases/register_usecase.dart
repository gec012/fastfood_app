import '../repositories/auth_repository.dart';
import '../entities/usuario.dart';

class RegisterUseCase {
  final AuthRepository repository;
  RegisterUseCase(this.repository);

  Future<Usuario?> call({
    required String email,
    required String password,
    required String nombre,
    String rol = 'cliente',
    String? telefono,
  }) async {
    return repository.register(
      email: email,
      password: password,
      nombre: nombre,
      rol: rol,
      telefono: telefono,
    );
  }
}

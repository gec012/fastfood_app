import '../entities/usuario.dart';

abstract class AuthRepository {
  Future<Usuario?> login(String email, String password);
  Future<Usuario?> register({
    required String email, 
    required String password, 
    required String nombre, 
    String rol = 'cliente',
    String? telefono,
  });
  Future<void> logout();
  Future<Usuario?> getCurrentUser();
  Stream<Usuario?> authStateChanges();
}

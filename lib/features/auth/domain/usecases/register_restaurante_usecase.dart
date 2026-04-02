import '../repositories/auth_repository.dart';
import '../../../restaurantes/domain/repositories/restaurante_repository.dart';

class RegisterRestauranteUseCase {
  final AuthRepository authRepository;
  final RestauranteRepository restauranteRepository;

  RegisterRestauranteUseCase({
    required this.authRepository,
    required this.restauranteRepository,
  });

  Future<void> call({
    required String email,
    required String password,
    required String nombreAdmin,
    required String nombreRestaurante,
    required String descripcion,
    required String categoria,
    required String tiempoEntrega,
    String? imagenUrl,
  }) async {
    // 1 — Registrar usuario
    final user = await authRepository.register(
      email: email,
      password: password,
      nombre: nombreAdmin,
      rol: 'restaurante',
    );

    if (user == null) throw Exception('Error al registrar usuario');

    // 2 — Crear el restaurante (Vía repositorio de restaurantes)
    // Nota: Necesitamos que el RestauranteRepository tenga este método.
    // Asumimos que se implementará para seguir el flujo.
    await restauranteRepository.crearRestaurantePendiente(
      ownerId: user.id,
      nombre: nombreRestaurante,
      descripcion: descripcion,
      categoria: categoria,
      tiempoEntrega: tiempoEntrega,
      imagenUrl: imagenUrl,
    );
  }
}

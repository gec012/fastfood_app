import '../entities/restaurante.dart';
import '../entities/producto.dart';

abstract class RestauranteRepository {
  Future<List<Restaurante>> getRestaurantes();
  Future<Restaurante>       getRestaurante(String id);
  Future<List<Producto>>    getProductos(String restauranteId);
  Future<void>              crearRestaurantePendiente({
    required String ownerId,
    required String nombre,
    required String descripcion,
    required String categoria,
    required String tiempoEntrega,
    String? imagenUrl,
  });
}

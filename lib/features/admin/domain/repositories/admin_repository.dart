import '../../../restaurantes/domain/entities/producto.dart';

/// Contrato para las operaciones del admin sobre su menú
abstract class AdminRepository {
  Future<List<Producto>> getProductos(String restauranteId);
  Future<void>           crearProducto(Map<String, dynamic> datos);
  Future<void>           editarProducto(String id, Map<String, dynamic> datos);
  Future<void>           eliminarProducto(String id);
  Future<void>           toggleDisponible(String id, bool disponible);
}

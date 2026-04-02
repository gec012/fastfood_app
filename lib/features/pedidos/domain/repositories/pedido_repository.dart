import '../entities/pedido.dart';
import '../entities/seguimiento.dart';

abstract class PedidoRepository {
  /// Trae todos los pedidos de un restaurante
  Future<List<Pedido>> getPedidosPorRestaurante(String restauranteId);

  /// Cambia el estado de un pedido
  Future<void> cambiarEstado(String pedidoId, String nuevoEstado);

  /// Escucha cambios en tiempo real de los pedidos
  Stream<List<Pedido>> escucharPedidos(String restauranteId);

  /// Escucha el seguimiento detallado de un pedido
  Stream<List<Seguimiento>> watchSeguimiento(String pedidoId);

  // Mantengo estos para no romper SeguimientoScreen y AdminPanel general por ahora
  Stream<Pedido> watchPedido(String id);
  Stream<List<Pedido>> watchTodosLosPedidos();
  Future<Pedido> getPedidoById(String id);
  Future<List<Pedido>> getHistorial(String userId);
  Future<List<Pedido>> getPedidosActivos(String userId);

  Future<String> crearPedido({
    required String userId,
    required String restauranteId,
    required String direccionId,
    required double total,
    required String metodoPago,
    required List<Map<String, dynamic>> items,
  });

  Stream<List<Pedido>> watchPedidosActivos(String userId);
}

import '../../../auth/domain/repositories/direccion_repository.dart';
import '../../../pedidos/domain/repositories/pedido_repository.dart';
import '../entities/carrito_item.dart';

class ProcesarCheckoutUseCase {
  final PedidoRepository pedidoRepository;
  final DireccionRepository direccionRepository;

  ProcesarCheckoutUseCase({
    required this.pedidoRepository,
    required this.direccionRepository,
  });

  Future<String> call({
    required String userId,
    required String calle,
    required String numero,
    required String ciudad,
    required String metodoPago,
    required double total,
    required List<CarritoItem> items,
  }) async {
    // 1. Obtener o crear dirección
    final direccionId = await direccionRepository.obtenerOCrearDireccion(
      userId: userId,
      calle:  calle,
      numero: numero,
      ciudad: ciudad,
    );

    // 2. Crear pedido y items
    final pedidoId = await pedidoRepository.crearPedido(
      userId:         userId,
      restauranteId:  items.first.restauranteId,
      direccionId:    direccionId,
      total:          total,
      metodoPago:     metodoPago,
      items: items.map((item) => {
        'producto_id':     item.productoId,
        'cantidad':        item.cantidad,
        'precio_unitario': item.precio,
      }).toList(),
    );

    return pedidoId;
  }
}

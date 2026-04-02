/// Entidad Pedido — representa un pedido en el sistema.
class Pedido {
  final String  id;
  final String  userId;
  final String  restauranteId;
  final String? direccionId;
  final String  estado;
  final double  total;
  final String? metodoPago;
  final DateTime createdAt;

  /// Datos relacionados — se cargan junto con el pedido
  final String? clienteEmail;
  final String? restauranteNombre;
  final String? direccionCompleta;
  final List<PedidoItemDetalle> items;

  const Pedido({
    required this.id,
    required this.userId,
    required this.restauranteId,
    this.direccionId,
    required this.estado,
    required this.total,
    this.metodoPago,
    required this.createdAt,
    this.clienteEmail,
    this.restauranteNombre,
    this.direccionCompleta,
    this.items = const [],
  });
}

/// Detalle de un item dentro del pedido
class PedidoItemDetalle {
  final String id;
  final String productoNombre;
  final int    cantidad;
  final double precioUnitario;

  const PedidoItemDetalle({
    required this.id,
    required this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get subtotal => precioUnitario * cantidad;
}

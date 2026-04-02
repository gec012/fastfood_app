import '../../domain/entities/pedido.dart';

class PedidoModel extends Pedido {
  const PedidoModel({
    required super.id,
    required super.userId,
    required super.restauranteId,
    super.direccionId,
    required super.estado,
    required super.total,
    super.metodoPago,
    required super.createdAt,
    super.clienteEmail,
    super.restauranteNombre,
    super.direccionCompleta,
    super.items,
  });

  factory PedidoModel.fromMap(Map<String, dynamic> map) {
    // Parsear items si vienen incluidos
    List<PedidoItemDetalle> itemsList = [];
    if (map['pedido_items'] != null) {
      itemsList = (map['pedido_items'] as List).map((item) {
        return PedidoItemDetalle(
          id:             item['id']             ?? '',
          productoNombre: item['productos']?['nombre'] ?? 'Producto',
          cantidad:       item['cantidad']        ?? 1,
          precioUnitario: (item['precio_unitario'] as num?)?.toDouble() ?? 0,
        );
      }).toList();
    }

    // Parsear dirección si viene incluida
    String? direccionStr;
    if (map['direcciones'] != null) {
      final d = map['direcciones'];
      direccionStr = '${d['calle']} ${d['numero']}, ${d['ciudad']}';
    }

    return PedidoModel(
      id:                 map['id']              ?? '',
      userId:             map['user_id']         ?? '',
      restauranteId:      map['restaurante_id']  ?? '',
      direccionId:        map['direccion_id'],
      estado:             map['estado']          ?? 'pendiente_pago',
      total:              (map['total'] as num?)?.toDouble() ?? 0,
      metodoPago:         map['metodo_pago'],
      createdAt:          DateTime.parse(map['created_at']),
      restauranteNombre:  map['restaurantes']?['nombre'],
      direccionCompleta:  direccionStr,
      items:              itemsList,
    );
  }
}

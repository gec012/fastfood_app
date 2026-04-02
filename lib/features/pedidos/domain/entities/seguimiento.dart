class Seguimiento {
  final String id;
  final String pedidoId;
  final String estado;
  final String descripcion;
  final DateTime createdAt;

  Seguimiento({
    required this.id,
    required this.pedidoId,
    required this.estado,
    required this.descripcion,
    required this.createdAt,
  });

  factory Seguimiento.fromJson(Map<String, dynamic> json) {
    return Seguimiento(
      id:          json['id'],
      pedidoId:    json['pedido_id'],
      estado:      json['estado'],
      descripcion: json['descripcion'],
      createdAt:   DateTime.parse(json['created_at']),
    );
  }
}

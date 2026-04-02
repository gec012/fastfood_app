import '../../domain/entities/resena.dart';

class ResenaModel extends Resena {
  const ResenaModel({
    required super.id,
    required super.pedidoId,
    required super.restauranteId,
    required super.usuarioId,
    required super.calificacion,
    super.comentario,
    required super.createdAt,
    super.usuarioNombre,
  });

  factory ResenaModel.fromMap(Map<String, dynamic> map) {
    // Si hacemos JOIN con la tabla de profiles de auth o metadata:
    String? nombre;
    if (map['auth_users'] != null && map['auth_users']['raw_user_meta_data'] != null) {
      nombre = map['auth_users']['raw_user_meta_data']['nombre'];
    }

    return ResenaModel(
      id: map['id'] ?? '',
      pedidoId: map['pedido_id'] ?? '',
      restauranteId: map['restaurante_id'] ?? '',
      usuarioId: map['usuario_id'] ?? '',
      calificacion: map['calificacion'] ?? 5,
      comentario: map['comentario'],
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : DateTime.now(),
      usuarioNombre: nombre,
    );
  }
}

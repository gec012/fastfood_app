class Notificacion {
  final String   id;
  final String   userId;
  final String   titulo;
  final String   mensaje;
  final bool     leida;
  final DateTime createdAt;
 
  const Notificacion({
    required this.id,
    required this.userId,
    required this.titulo,
    required this.mensaje,
    this.leida = false,
    required this.createdAt,
  });

  factory Notificacion.fromMap(Map<String, dynamic> map) {
    return Notificacion(
      id:        map['id']              ?? '',
      userId:    map['user_id']         ?? '',
      titulo:    map['titulo']          ?? '',
      mensaje:   map['mensaje']         ?? '',
      leida:     map['leida']           ?? false,
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

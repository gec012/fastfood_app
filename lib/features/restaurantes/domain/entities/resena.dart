class Resena {
  final String id;
  final String pedidoId;
  final String restauranteId;
  final String usuarioId;
  final int calificacion;
  final String? comentario;
  final DateTime createdAt;

  // Campos adicionales útiles para UI, si hacemos join con usuarios
  final String? usuarioNombre;

  const Resena({
    required this.id,
    required this.pedidoId,
    required this.restauranteId,
    required this.usuarioId,
    required this.calificacion,
    this.comentario,
    required this.createdAt,
    this.usuarioNombre,
  });
}

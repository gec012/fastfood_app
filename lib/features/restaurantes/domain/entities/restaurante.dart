/// Entidad Restaurante — el objeto puro de negocio.
/// No sabe nada de Supabase ni de JSON.
class Restaurante {
  final String  id;
  final String  nombre;
  final String? descripcion;
  final String? imagenUrl;
  final String? categoria;
  final String? tiempoEntrega;
  final double  costoEnvio;
  final double  rating;
  final int     cantidadCalificaciones;
  final bool    activo;
  /// Estado de aprobación: 'pendiente' | 'aprobado' | 'rechazado'
  final String  estado;
  final String? motivoRechazo;

  const Restaurante({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.imagenUrl,
    this.categoria,
    this.tiempoEntrega,
    required this.costoEnvio,
    required this.rating,
    this.cantidadCalificaciones = 0,
    required this.activo,
    this.estado = 'aprobado',
    this.motivoRechazo,
  });

  bool get esPendiente  => estado == 'pendiente';
  bool get esAprobado   => estado == 'aprobado';
  bool get esRechazado  => estado == 'rechazado';
}

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/restaurante.dart';

/// RestauranteModel — extiende la entidad y agrega
/// la lógica de parsear datos de Supabase.
class RestauranteModel extends Restaurante {
  const RestauranteModel({
    required super.id,
    required super.nombre,
    super.descripcion,
    super.imagenUrl,
    super.categoria,
    super.tiempoEntrega,
    required super.costoEnvio,
    required super.rating,
    super.cantidadCalificaciones = 0,
    required super.activo,
    super.estado,
    super.motivoRechazo,
  });

  factory RestauranteModel.fromMap(Map<String, dynamic> map) {
    return RestauranteModel(
      id:            map['id']              ?? '',
      nombre:        map['nombre']          ?? '',
      descripcion:   map['descripcion'],
      imagenUrl:     (map['imagen_url'] as String?)?.replaceAll('http://localhost:8000', AppConstants.supabaseUrl),
      categoria:     map['categoria'],
      tiempoEntrega: map['tiempo_entrega'],
      costoEnvio:    (map['costo_envio'] as num?)?.toDouble() ?? 0,
      rating:        (map['calificacion_promedio'] as num?)?.toDouble() ?? (map['rating'] as num?)?.toDouble() ?? 0,
      cantidadCalificaciones: map['cantidad_calificaciones'] as int? ?? 0,
      activo:        map['activo']          ?? true,
      estado:        map['estado']          ?? 'aprobado',
      motivoRechazo: map['motivo_rechazo'],
    );
  }
}


import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../../core/constants/supabase_provider.dart';

// ── Modelos ligeros ──────────────────────────────────────

class RestauranteResumen {
  final String  id;
  final String  nombre;
  final String? categoria;
  final String? imagenUrl;
  final String  estado;
  final String? motivoRechazo;
  final String? ownerEmail;

  const RestauranteResumen({
    required this.id,
    required this.nombre,
    this.categoria,
    this.imagenUrl,
    required this.estado,
    this.motivoRechazo,
    this.ownerEmail,
  });

  factory RestauranteResumen.fromMap(Map<String, dynamic> map) {
    return RestauranteResumen(
      id:            map['id']             ?? '',
      nombre:        map['nombre']         ?? '',
      categoria:     map['categoria'],
      imagenUrl:     map['imagen_url'],
      estado:        map['estado']         ?? 'pendiente',
      motivoRechazo: map['motivo_rechazo'],
    );
  }
}

// ── Providers ─────────────────────────────────────────────

/// Lista todos los restaurantes agrupados por estado
final superAdminRestaurantesProvider =
    FutureProvider.family<List<RestauranteResumen>, String>((ref, estado) async {
  final supabase = ref.read(supabaseProvider);

  final response = await supabase
      .from('restaurantes')
      .select('id, nombre, categoria, imagen_url, estado, motivo_rechazo')
      .eq('estado', estado)
      .order('nombre');

  return (response as List)
      .map((map) => RestauranteResumen.fromMap(map))
      .toList();
});

/// Acción: aprobar restaurante
Future<void> aprobarRestaurante(SupabaseClient supabase, String id) async {
  await supabase
      .from('restaurantes')
      .update({'estado': 'aprobado', 'activo': true, 'motivo_rechazo': null})
      .eq('id', id);
}

/// Acción: aprobar restaurante con promoción (30 días de regalo)
Future<void> aprobarConPromocion(SupabaseClient supabase, String id) async {
  final vence = DateTime.now().add(const Duration(days: 30)).toIso8601String();
  await supabase
      .from('restaurantes')
      .update({
        'estado': 'aprobado', 
        'activo': true, 
        'motivo_rechazo': null,
        'es_promocion': true,
        'promocion_vence_at': vence
      })
      .eq('id', id);
}

/// Acción: rechazar restaurante con motivo
Future<void> rechazarRestaurante(
    SupabaseClient supabase, String id, String motivo) async {
  await supabase
      .from('restaurantes')
      .update({'estado': 'rechazado', 'activo': false, 'motivo_rechazo': motivo})
      .eq('id', id);
}

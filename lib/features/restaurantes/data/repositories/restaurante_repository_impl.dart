import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/restaurante.dart';
import '../../domain/entities/producto.dart';
import '../../domain/repositories/restaurante_repository.dart';
import '../models/restaurante_model.dart';
import '../models/producto_model.dart';

class RestauranteRepositoryImpl implements RestauranteRepository {
  final SupabaseClient _supabase;
  RestauranteRepositoryImpl(this._supabase);

  @override
  Future<List<Restaurante>> getRestaurantes() async {
    final response = await _supabase
        .from('restaurantes')
        .select()
        .eq('activo', true)
        .order('rating', ascending: false);

    return (response as List)
        .map((map) => RestauranteModel.fromMap(map))
        .toList();
  }

  @override
  Future<Restaurante> getRestaurante(String id) async {
    final response = await _supabase
        .from('restaurantes')
        .select()
        .eq('id', id)
        .single();

    return RestauranteModel.fromMap(response);
  }

  @override
  Future<List<Producto>> getProductos(String restauranteId) async {
    final response = await _supabase
        .from('productos')
        .select()
        .eq('restaurante_id', restauranteId)
        .eq('disponible', true)
        .order('categoria');

    return (response as List)
        .map((map) => ProductoModel.fromMap(map))
        .toList();
  }

  @override
  Future<void> crearRestaurantePendiente({
    required String ownerId,
    required String nombre,
    required String descripcion,
    required String categoria,
    required String tiempoEntrega,
    String? imagenUrl,
  }) async {
    // 1 — Crear el restaurante
    final res = await _supabase.from('restaurantes').insert({
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'tiempo_entrega': tiempoEntrega,
      'owner_id': ownerId,
      'activo': false,
      'estado': 'pendiente',
      'imagen_url': imagenUrl,
    }).select().single();

    final restauranteId = res['id'];

    // 2 — Vincular admin
    await _supabase.from('restaurante_admins').insert({
      'user_id': ownerId,
      'restaurante_id': restauranteId,
    });
  }
}

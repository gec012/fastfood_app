import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../restaurantes/domain/entities/producto.dart';
import '../../../restaurantes/data/models/producto_model.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  final SupabaseClient _supabase;
  AdminRepositoryImpl(this._supabase);

  @override
  Future<List<Producto>> getProductos(String restauranteId) async {
    final response = await _supabase
        .from('productos')
        .select()
        .eq('restaurante_id', restauranteId)
        .order('categoria');

    return (response as List)
        .map((map) => ProductoModel.fromMap(map))
        .toList();
  }

  @override
  Future<void> crearProducto(Map<String, dynamic> datos) async {
    await _supabase.from('productos').insert(datos);
  }

  @override
  Future<void> editarProducto(String id, Map<String, dynamic> datos) async {
    await _supabase.from('productos').update(datos).eq('id', id);
  }

  @override
  Future<void> eliminarProducto(String id) async {
    await _supabase.from('productos').delete().eq('id', id);
  }

  @override
  Future<void> toggleDisponible(String id, bool disponible) async {
    await _supabase
        .from('productos')
        .update({'disponible': disponible})
        .eq('id', id);
  }
}

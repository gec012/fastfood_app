import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/resena.dart';
import '../../domain/repositories/resenas_repository.dart';
import '../models/resena_model.dart';

class ResenasRepositoryImpl implements ResenasRepository {
  final SupabaseClient _client;

  ResenasRepositoryImpl(this._client);

  @override
  Future<void> agregarResena(Resena resena) async {
    await _client.from('resenas').insert({
      'pedido_id': resena.pedidoId,
      'restaurante_id': resena.restauranteId,
      'usuario_id': resena.usuarioId,
      'calificacion': resena.calificacion,
      'comentario': resena.comentario,
    });
  }

  @override
  Future<List<Resena>> obtenerResenasPorRestaurante(String restauranteId) async {
    // Si tienes una vista o función para traer meta data del usuario, úsala.
    // Aquí hacemos un select simple por ahora.
    final response = await _client
        .from('resenas')
        .select()
        .eq('restaurante_id', restauranteId)
        .order('created_at', ascending: false);
    
    return (response as List).map((json) => ResenaModel.fromMap(json)).toList();
  }

  @override
  Future<bool> usuarioYaCalificoPedido(String pedidoId) async {
    final response = await _client
        .from('resenas')
        .select('id')
        .eq('pedido_id', pedidoId)
        .maybeSingle();
    return response != null;
  }
}

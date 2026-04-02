import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/seguimiento.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../models/pedido_model.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  final SupabaseClient _supabase;
  PedidoRepositoryImpl(this._supabase);

  @override
  Future<List<Pedido>> getPedidosPorRestaurante(String restauranteId) async {
    final response = await _supabase
        .from('pedidos')
        .select('''
          *,
          restaurantes(nombre),
          direcciones(calle, numero, ciudad),
          pedido_items(
            id, cantidad, precio_unitario,
            productos(nombre)
          )
        ''')
        .eq('restaurante_id', restauranteId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((map) => PedidoModel.fromMap(map))
        .toList();
  }

  @override
  Future<void> cambiarEstado(String pedidoId, String nuevoEstado) async {
    // Actualizar el estado del pedido
    await _supabase
        .from('pedidos')
        .update({'estado': nuevoEstado})
        .eq('id', pedidoId);

    // Registrar en el seguimiento
    await _supabase.from('seguimiento').insert({
      'pedido_id':   pedidoId,
      'estado':      nuevoEstado,
      'descripcion': _descripcionEstado(nuevoEstado),
    });
  }

  @override
  Stream<List<Pedido>> escucharPedidos(String restauranteId) {
    return _supabase
        .from('pedidos')
        .stream(primaryKey: ['id'])
        .eq('restaurante_id', restauranteId)
        .map((data) => data
            .map((map) => PedidoModel.fromMap(map))
            .toList());
  }

  @override
  Stream<Pedido> watchPedido(String id) {
    return _supabase
        .from('pedidos')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((list) {
          if (list.isEmpty) throw Exception('Pedido no encontrado');
          return PedidoModel.fromMap(list.first);
        });
  }

  @override
  Stream<List<Pedido>> watchTodosLosPedidos() {
    return _supabase
        .from('pedidos')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((list) => list.map((json) => PedidoModel.fromMap(json)).toList());
  }

  @override
  Future<Pedido> getPedidoById(String id) async {
    final res = await _supabase
        .from('pedidos')
        .select('''
          *,
          restaurantes(nombre),
          direcciones(calle, numero, ciudad),
          pedido_items(
            id, cantidad, precio_unitario,
            productos(nombre)
          )
        ''')
        .eq('id', id)
        .single();
    
    return PedidoModel.fromMap(res);
  }

  @override
  Stream<List<Seguimiento>> watchSeguimiento(String pedidoId) {
    // Implementación para el historial de estados
    return _supabase
        .from('seguimiento')
        .stream(primaryKey: ['id'])
        .eq('pedido_id', pedidoId)
        .order('created_at', ascending: true)
        .map((list) => list.map((json) => Seguimiento.fromJson(json)).toList());
  }

  @override
  Future<List<Pedido>> getHistorial(String userId) async {
    final response = await _supabase
        .from('pedidos')
        .select('''
          *,
          restaurantes(nombre),
          pedido_items(
            id, cantidad, precio_unitario,
            productos(nombre)
          )
        ''')
        .eq('user_id', userId)
        .eq('estado', 'entregado')
        .order('created_at', ascending: false);

    return (response as List)
        .map((map) => PedidoModel.fromMap(map))
        .toList();
  }

  @override
  Future<List<Pedido>> getPedidosActivos(String userId) async {
    final response = await _supabase
        .from('pedidos')
        .select('''
          *,
          restaurantes(nombre),
          pedido_items(
            id, cantidad, precio_unitario,
            productos(nombre)
          )
        ''')
        .eq('user_id', userId)
        .not('estado', 'in', '("entregado", "cancelado")')
        .order('created_at', ascending: false);

    return (response as List)
        .map((map) => PedidoModel.fromMap(map))
        .toList();
  }

  @override
  Future<String> crearPedido({
    required String userId,
    required String restauranteId,
    required String direccionId,
    required double total,
    required String metodoPago,
    required List<Map<String, dynamic>> items,
  }) async {
    // LLAMAMOS a la Función RPC en Postgres en lugar de hacer
    // 3 peticiones separadas por red.
    final response = await _supabase.rpc('crear_pedido', params: {
      'p_user_id': userId,
      'p_restaurante_id': restauranteId,
      'p_direccion_id': direccionId,
      'p_total': total,
      'p_metodo_pago': metodoPago,
      'p_items': items,
    });

    return response.toString();
  }

  @override
  Stream<List<Pedido>> watchPedidosActivos(String userId) {
    // Escuchamos cambios generales en la tabla pedidos para este usuario
    return _supabase
        .from('pedidos')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .asyncMap((_) => getPedidosActivos(userId));
  }

  String _descripcionEstado(String estado) {
    switch (estado) {
      case 'pagado':        return 'Pago confirmado';
      case 'preparando':    return 'El restaurante está preparando tu pedido';
      case 'enviado':       return 'Tu pedido está en camino';
      case 'entregado':     return 'Pedido entregado. ¡Buen provecho!';
      case 'cancelado':     return 'Pedido cancelado';
      default:              return estado;
    }
  }
}

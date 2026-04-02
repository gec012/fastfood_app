import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../../pedidos/data/repositories/pedido_repository_impl.dart';
import '../../../pedidos/domain/entities/pedido.dart';
import '../../../pedidos/domain/repositories/pedido_repository.dart';

final pedidoRepositoryProvider = Provider<PedidoRepository>(
  (ref) => PedidoRepositoryImpl(ref.read(supabaseProvider)),
);

/// Trae el restaurante del usuario logueado
final miRestauranteIdProvider = FutureProvider<String>((ref) async {
  final userId   = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return '';

  final supabase = ref.read(supabaseProvider);

  // Buscar en restaurante_admins
  final response = await supabase
      .from('restaurante_admins')
      .select('restaurante_id')
      .eq('user_id', userId)
      .maybeSingle();

  if (response == null) return '';
  return response['restaurante_id'] as String;
});

/// Trae el mapa completo del restaurante (id + estado + motivo_rechazo)
final miRestauranteInfoProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final restauranteId = await ref.watch(miRestauranteIdProvider.future);
  if (restauranteId.isEmpty) return null;

  final supabase = ref.read(supabaseProvider);
  final response = await supabase
      .from('restaurantes')
      .select('id, estado, motivo_rechazo, nombre')
      .eq('id', restauranteId)
      .maybeSingle();

  return response;
});

/// Pedidos del restaurante del admin logueado
final adminPedidosProvider = StreamProvider<List<Pedido>>((ref) async* {
  final restauranteId = await ref.watch(miRestauranteIdProvider.future);
  if (restauranteId.isEmpty) {
    yield [];
    return;
  }

  final repo = ref.read(pedidoRepositoryProvider);
  yield* repo.escucharPedidos(restauranteId);
});

/// Detalle de un pedido en tiempo real (reacciona a cambios de estado)
final adminPedidoDetalleProvider = StreamProvider.family<Pedido, String>((ref, pedidoId) {
  final repo     = ref.read(pedidoRepositoryProvider);
  final supabase = ref.read(supabaseProvider);

  return supabase
      .from('pedidos')
      .stream(primaryKey: ['id'])
      .eq('id', pedidoId)
      .asyncMap((event) async {
        return await repo.getPedidoById(pedidoId);
      });
});

/// Métricas simples para el admin del restaurante
/// Métricas simples para el admin del restaurante
final adminMetricasProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final pedidos = await ref.watch(adminPedidosProvider.future);
  
  double totalVentas = 0;
  int cancelados = 0;
  int completados = 0;
  final Map<String, int> productCounts = {};

  for (final p in pedidos) {
    if (p.estado == 'entregado') {
      totalVentas += p.total;
      completados++;
      for (final item in p.items) {
        productCounts[item.productoNombre] = (productCounts[item.productoNombre] ?? 0) + item.cantidad;
      }
    } else if (p.estado == 'cancelado') {
      cancelados++;
    }
  }

  final sortedProducts = productCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final topProductos = sortedProducts.take(5).map((e) => {'nombre': e.key, 'cantidad': e.value}).toList();

  return {
    'totalVentas': totalVentas,
    'totalPedidos': pedidos.length,
    'completados': completados,
    'cancelados': cancelados,
    'ticketPromedio': completados > 0 ? (totalVentas / completados) : 0,
    'topProductos': topProductos,
  };
});

/// Lista de productos para gestionar promociones
final adminProductosProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final restauranteId = await ref.watch(miRestauranteIdProvider.future);
  if (restauranteId.isEmpty) return [];

  final supabase = ref.read(supabaseProvider);
  final response = await supabase
      .from('productos')
      .select('*')
      .eq('restaurante_id', restauranteId)
      .order('nombre');

  return List<Map<String, dynamic>>.from(response);
});

/// Acción: actualizar precio de oferta
Future<void> updatePrecioOferta(SupabaseClient supabase, String productoId, double? nuevoPrecio) async {
  await supabase
      .from('productos')
      .update({'precio_oferta': nuevoPrecio})
      .eq('id', productoId);
}

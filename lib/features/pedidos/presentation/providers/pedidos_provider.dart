import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../data/repositories/pedido_repository_impl.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/entities/seguimiento.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../../domain/usecases/watch_pedido_usecase.dart';
import '../../domain/usecases/watch_seguimiento_usecase.dart';
import '../../domain/usecases/watch_todos_los_pedidos_usecase.dart';
import '../../domain/usecases/watch_pedidos_por_restaurante_usecase.dart';
import '../../domain/usecases/cambiar_estado_pedido_usecase.dart';
import '../../domain/usecases/get_historial_usecase.dart';
import '../../domain/usecases/get_pedidos_activos_usecase.dart';

final pedidoRepositoryProvider = Provider<PedidoRepository>(
  (ref) => PedidoRepositoryImpl(ref.read(supabaseProvider)),
);

// UseCases Providers
final watchPedidoUseCaseProvider = Provider((ref) => WatchPedidoUseCase(ref.watch(pedidoRepositoryProvider)));
final watchSeguimientoUseCaseProvider = Provider((ref) => WatchSeguimientoUseCase(ref.watch(pedidoRepositoryProvider)));
final watchTodosLosPedidosUseCaseProvider = Provider((ref) => WatchTodosLosPedidosUseCase(ref.watch(pedidoRepositoryProvider)));
final watchPedidosPorRestauranteUseCaseProvider = Provider((ref) => WatchPedidosPorRestauranteUseCase(ref.watch(pedidoRepositoryProvider)));
final cambiarEstadoPedidoUseCaseProvider = Provider((ref) => CambiarEstadoPedidoUseCase(ref.watch(pedidoRepositoryProvider)));
final getHistorialUseCaseProvider = Provider((ref) => GetHistorialUseCase(ref.watch(pedidoRepositoryProvider)));
final getPedidosActivosUseCaseProvider = Provider((ref) => GetPedidosActivosUseCase(ref.watch(pedidoRepositoryProvider)));

/// Provider para seguir un pedido específico en tiempo real
final pedidoStreamProvider = StreamProvider.family<Pedido, String>((ref, id) {
  return ref.watch(watchPedidoUseCaseProvider).call(id);
});

/// Provider para el historial de seguimiento en tiempo real
final seguimientoStreamProvider = StreamProvider.family<List<Seguimiento>, String>((ref, pedidoId) {
  return ref.watch(watchSeguimientoUseCaseProvider).call(pedidoId);
});

/// Provider para el panel de admin (todos los pedidos en tiempo real)
final adminOrdersProvider = StreamProvider<List<Pedido>>((ref) {
  return ref.watch(watchTodosLosPedidosUseCaseProvider).call();
});

/// Provider para escuchar pedidos por restaurante id
final restaurantOrdersProvider = StreamProvider.family<List<Pedido>, String>((ref, restauranteId) {
  return ref.watch(watchPedidosPorRestauranteUseCaseProvider).call(restauranteId);
});

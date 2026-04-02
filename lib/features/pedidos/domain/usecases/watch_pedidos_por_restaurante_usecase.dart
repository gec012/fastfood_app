import '../repositories/pedido_repository.dart';
import '../entities/pedido.dart';

class WatchPedidosPorRestauranteUseCase {
  final PedidoRepository repository;
  WatchPedidosPorRestauranteUseCase(this.repository);

  Stream<List<Pedido>> call(String restauranteId) {
    return repository.escucharPedidos(restauranteId);
  }
}

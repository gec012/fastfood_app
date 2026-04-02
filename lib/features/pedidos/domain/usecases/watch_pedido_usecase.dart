import '../repositories/pedido_repository.dart';
import '../entities/pedido.dart';

class WatchPedidoUseCase {
  final PedidoRepository repository;
  WatchPedidoUseCase(this.repository);

  Stream<Pedido> call(String id) {
    return repository.watchPedido(id);
  }
}

import '../repositories/pedido_repository.dart';
import '../entities/pedido.dart';

class WatchTodosLosPedidosUseCase {
  final PedidoRepository repository;
  WatchTodosLosPedidosUseCase(this.repository);

  Stream<List<Pedido>> call() {
    return repository.watchTodosLosPedidos();
  }
}

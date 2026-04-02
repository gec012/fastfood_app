import '../repositories/pedido_repository.dart';
import '../entities/pedido.dart';

class GetPedidosActivosUseCase {
  final PedidoRepository repository;
  GetPedidosActivosUseCase(this.repository);

  Future<List<Pedido>> call(String userId) {
    return repository.getPedidosActivos(userId);
  }
}

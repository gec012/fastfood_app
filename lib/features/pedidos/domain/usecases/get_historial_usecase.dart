import '../repositories/pedido_repository.dart';
import '../entities/pedido.dart';

class GetHistorialUseCase {
  final PedidoRepository repository;
  GetHistorialUseCase(this.repository);

  Future<List<Pedido>> call(String userId) {
    return repository.getHistorial(userId);
  }
}

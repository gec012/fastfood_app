import '../repositories/pedido_repository.dart';
import '../entities/seguimiento.dart';

class WatchSeguimientoUseCase {
  final PedidoRepository repository;
  WatchSeguimientoUseCase(this.repository);

  Stream<List<Seguimiento>> call(String pedidoId) {
    return repository.watchSeguimiento(pedidoId);
  }
}

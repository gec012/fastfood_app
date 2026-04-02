import '../repositories/pedido_repository.dart';

class CambiarEstadoPedidoUseCase {
  final PedidoRepository repository;
  CambiarEstadoPedidoUseCase(this.repository);

  Future<void> call(String pedidoId, String nuevoEstado) {
    return repository.cambiarEstado(pedidoId, nuevoEstado);
  }
}

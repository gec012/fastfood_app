import '../repositories/resenas_repository.dart';

/// Caso de Uso para verificar si un usuario ya calificó un pedido específico.
class VerificarCalificacionUseCase {
  final ResenasRepository repository;

  VerificarCalificacionUseCase(this.repository);

  Future<bool> call(String pedidoId) async {
    return repository.usuarioYaCalificoPedido(pedidoId);
  }
}

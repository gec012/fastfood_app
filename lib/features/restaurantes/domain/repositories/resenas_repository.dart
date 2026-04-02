import '../entities/resena.dart';

abstract class ResenasRepository {
  Future<void> agregarResena(Resena resena);
  Future<List<Resena>> obtenerResenasPorRestaurante(String restauranteId);
  Future<bool> usuarioYaCalificoPedido(String pedidoId);
}

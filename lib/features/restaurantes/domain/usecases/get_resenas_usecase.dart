import '../entities/resena.dart';
import '../repositories/resenas_repository.dart';

/// Caso de Uso para obtener las reseñas de un restaurante específico.
class GetResenasUseCase {
  final ResenasRepository repository;

  GetResenasUseCase(this.repository);

  Future<List<Resena>> call(String restauranteId) async {
    return repository.obtenerResenasPorRestaurante(restauranteId);
  }
}

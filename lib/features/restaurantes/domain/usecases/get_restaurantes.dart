import '../entities/restaurante.dart';
import '../repositories/restaurante_repository.dart';

/// UseCase — obtener lista de restaurantes activos.
class GetRestaurantes {
  final RestauranteRepository repository;
  GetRestaurantes(this.repository);

  Future<List<Restaurante>> call() async {
    return repository.getRestaurantes();
  }
}

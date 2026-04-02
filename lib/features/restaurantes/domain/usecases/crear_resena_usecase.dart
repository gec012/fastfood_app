import '../entities/resena.dart';
import '../repositories/resenas_repository.dart';

/// Caso de Uso para crear una nueva reseña de un restaurante.
class CrearResenaUseCase {
  final ResenasRepository repository;

  CrearResenaUseCase(this.repository);

  Future<void> call(Resena resena) async {
    // Aquí se podrían agregar validaciones de negocio adicionales
    // (ej. longitud del comentario, palabras prohibidas, etc.)
    if (resena.calificacion < 1 || resena.calificacion > 5) {
      throw Exception('La calificación debe estar entre 1 y 5 estrellas');
    }
    
    return repository.agregarResena(resena);
  }
}

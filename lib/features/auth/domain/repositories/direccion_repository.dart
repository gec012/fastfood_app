import '../entities/direccion.dart';

abstract class DireccionRepository {
  Future<List<Direccion>> getDirecciones(String userId);
  Future<void> agregarDireccion({
    required String userId,
    required String calle,
    required String numero,
    required String ciudad,
    bool esPrincipal = false,
  });
  Future<void> eliminarDireccion(String id);
  Future<void> marcarPrincipal(String id, String userId);
  Future<String> obtenerOCrearDireccion({
    required String userId,
    required String calle,
    required String numero,
    required String ciudad,
  });

  Stream<List<Direccion>> watchDirecciones(String userId);
}

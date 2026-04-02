/// Entidad Producto — un item del menú de un restaurante.
class Producto {
  final String  id;
  final String  restauranteId;
  final String  nombre;
  final String? descripcion;
  final double  precio;
  final String? imagenUrl;
  final String? categoria;
  final bool    disponible;

  const Producto({
    required this.id,
    required this.restauranteId,
    required this.nombre,
    this.descripcion,
    required this.precio,
    this.imagenUrl,
    this.categoria,
    required this.disponible,
  });
}

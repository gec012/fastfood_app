
/// Un item dentro del carrito.
/// Guarda el producto y la cantidad seleccionada.
class CarritoItem {
  final String  productoId;
  final String  nombre;
  final double  precio;
  final String? imagenUrl;
  final String  restauranteId;
  final String  restauranteNombre;
  final double  costoEnvio;
  int           cantidad;

  CarritoItem({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.costoEnvio,
    this.imagenUrl,
    required this.restauranteId,
    required this.restauranteNombre,
    this.cantidad = 1,
  });

  double get subtotal => precio * cantidad;
}

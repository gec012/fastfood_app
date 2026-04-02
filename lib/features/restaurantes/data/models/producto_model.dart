import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/producto.dart';

class ProductoModel extends Producto {
  const ProductoModel({
    required super.id,
    required super.restauranteId,
    required super.nombre,
    super.descripcion,
    required super.precio,
    super.imagenUrl,
    super.categoria,
    required super.disponible,
  });

  factory ProductoModel.fromMap(Map<String, dynamic> map) {
    return ProductoModel(
      id:            map['id']             ?? '',
      restauranteId: map['restaurante_id'] ?? '',
      nombre:        map['nombre']         ?? '',
      descripcion:   map['descripcion'],
      precio:        (map['precio'] as num?)?.toDouble() ?? 0,
      imagenUrl:     (map['imagen_url'] as String?)?.replaceAll('http://localhost:8000', AppConstants.supabaseUrl),
      categoria:     map['categoria'],
      disponible:    map['disponible']     ?? true,
    );
  }
}

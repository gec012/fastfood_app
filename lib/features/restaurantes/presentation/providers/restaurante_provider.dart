import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../data/repositories/restaurante_repository_impl.dart';
import '../../domain/entities/restaurante.dart';
import '../../domain/entities/producto.dart';
import '../../domain/usecases/get_restaurantes.dart';
import '../../data/models/restaurante_model.dart';

final restauranteRepositoryProvider = Provider(
  (ref) => RestauranteRepositoryImpl(ref.read(supabaseProvider)),
);

final restaurantesProvider = FutureProvider<List<Restaurante>>((ref) async {
  final repo = ref.read(restauranteRepositoryProvider);
  return GetRestaurantes(repo)();
});

/// Provider que busca restaurantes por nombre o por producto que ofrece
final restaurantesBusquedaProvider =
    FutureProvider.family<List<Restaurante>, String>((ref, query) async {
  final supabase = ref.read(supabaseProvider);

  if (query.isEmpty) {
    // Sin búsqueda — solo restaurantes aprobados
    final response = await supabase
        .from('restaurantes')
        .select()
        .eq('activo', true)
        .eq('estado', 'aprobado')
        .order('rating', ascending: false);

    return (response as List)
        .map((map) => RestauranteModel.fromMap(map))
        .toList();
  }

  // Buscar restaurantes por nombre (solo aprobados)
  final porNombre = await supabase
      .from('restaurantes')
      .select()
      .eq('activo', true)
      .eq('estado', 'aprobado')
      .ilike('nombre', '%$query%');

  // Buscar restaurantes que tienen productos que coincidan
  final porProducto = await supabase
      .from('productos')
      .select('restaurante_id, restaurantes(*)')
      .ilike('nombre', '%$query%')
      .eq('disponible', true);

  // Combinar resultados sin duplicados
  final ids        = <String>{};
  final resultados = <Restaurante>[];

  for (final r in porNombre as List) {
    final rest = RestauranteModel.fromMap(r);
    if (ids.add(rest.id)) resultados.add(rest);
  }

  for (final p in porProducto as List) {
    if (p['restaurantes'] != null) {
      final rest = RestauranteModel.fromMap(p['restaurantes']);
      if (ids.add(rest.id)) resultados.add(rest);
    }
  }

  return resultados;
});

// Provider que recibe el ID del restaurante como parámetro
final restauranteProvider = FutureProvider.family<Restaurante, String>(
  (ref, id) async {
    final repo = ref.read(restauranteRepositoryProvider);
    return repo.getRestaurante(id);
  },
);

// Provider de productos por restaurante
final productosProvider = FutureProvider.family<List<Producto>, String>(
  (ref, restauranteId) async {
    final repo = ref.read(restauranteRepositoryProvider);
    return repo.getProductos(restauranteId);
  },
);

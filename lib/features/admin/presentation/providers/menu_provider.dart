import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../data/repositories/admin_repository_impl.dart';
import '../../domain/repositories/admin_repository.dart';
import '../../../restaurantes/domain/entities/producto.dart';
import 'admin_provider.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepositoryImpl(ref.read(supabaseProvider)),
);

/// Productos del restaurante del admin logueado
final menuAdminProvider = FutureProvider<List<Producto>>((ref) async {
  final restauranteId = await ref.watch(miRestauranteIdProvider.future);
  if (restauranteId.isEmpty) return [];

  final repo = ref.read(adminRepositoryProvider);
  return repo.getProductos(restauranteId);
});

/// Reemplazo de restauranteIdProvider para usar el del admin logueado
final restauranteIdProvider = FutureProvider<String>((ref) async {
  return ref.watch(miRestauranteIdProvider.future);
});

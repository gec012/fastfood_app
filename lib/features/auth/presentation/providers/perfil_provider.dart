import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../data/repositories/direccion_repository_impl.dart';
import '../../domain/entities/direccion.dart';
import '../../domain/repositories/direccion_repository.dart';

final direccionRepositoryProvider = Provider<DireccionRepository>(
  (ref) => DireccionRepositoryImpl(ref.read(supabaseProvider)),
);

/// Direcciones únicas del usuario actual en tiempo real
final direccionesProvider = StreamProvider<List<Direccion>>((ref) {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return Stream.value([]);

  final repo = ref.read(direccionRepositoryProvider);
  return repo.watchDirecciones(userId);
});

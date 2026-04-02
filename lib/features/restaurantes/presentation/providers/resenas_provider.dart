import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/repositories/resenas_repository.dart';
import '../../domain/repositories/resenas_repository.dart' as domain;
import '../../domain/entities/resena.dart';
import '../../domain/usecases/crear_resena_usecase.dart';
import '../../domain/usecases/get_resenas_usecase.dart';
import '../../domain/usecases/verificar_calificacion_usecase.dart';

// Proveedor del Repositorio (Implementación)
final resenasRepositoryProvider = Provider<domain.ResenasRepository>((ref) {
  return ResenasRepositoryImpl(Supabase.instance.client);
});

// Proveedores de UseCases
final crearResenaUseCaseProvider = Provider((ref) => CrearResenaUseCase(ref.watch(resenasRepositoryProvider)));
final getResenasUseCaseProvider = Provider((ref) => GetResenasUseCase(ref.watch(resenasRepositoryProvider)));
final verificarCalificacionUseCaseProvider = Provider((ref) => VerificarCalificacionUseCase(ref.watch(resenasRepositoryProvider)));

// Proveedor de la lista de reseñas por restaurante (usa el UseCase)
final resenasRestauranteProvider = FutureProvider.family<List<Resena>, String>((ref, restauranteId) {
  return ref.watch(getResenasUseCaseProvider).call(restauranteId);
});

// Proveedor para saber si un pedido ya fue calificado (usa el UseCase)
final yaCalificoProvider = FutureProvider.family<bool, String>((ref, pedidoId) {
  return ref.watch(verificarCalificacionUseCaseProvider).call(pedidoId);
});

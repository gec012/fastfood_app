import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/pedido.dart';
import './pedidos_provider.dart';

/// Trae el historial de pedidos del usuario logueado
final historialProvider = FutureProvider<List<Pedido>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];

  return ref.watch(getHistorialUseCaseProvider).call(user.id);
});

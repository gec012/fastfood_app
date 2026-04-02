import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/pedido.dart';
import './pedidos_provider.dart';

/// Trae los pedidos del usuario que aún no han sido entregados ni cancelados en tiempo real
final pedidosActivosProvider = StreamProvider<List<Pedido>>((ref) {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return Stream.value([]);

  // Escuchamos cambios en la tabla pedidos para este usuario
  final repo = ref.read(pedidoRepositoryProvider);
  return repo.watchPedidosActivos(user.id).asyncMap((_) async {
    // Cada vez que cambie algo en la tabla pedidos, refrescamos la lista con todos los joins
    return ref.read(getPedidosActivosUseCaseProvider).call(user.id);
  });
});

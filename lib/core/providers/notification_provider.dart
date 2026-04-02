import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/pedidos/data/models/notificacion_model.dart';

/// Provider que escucha en tiempo real las notificaciones del usuario logueado.
/// Retorna solo la última notificación recibida para disparar el mensaje.
final notificationUpdatesProvider = StreamProvider<Notificacion>((ref) async* {
  final supabase = Supabase.instance.client;
  final userId   = supabase.auth.currentUser?.id;

  if (userId == null) return;
  
  final stream = supabase
      .from('notificaciones')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId)
      .order('created_at', ascending: true);

  String? lastSeenId;
  bool isFirstLoad = true;

  await for (final list in stream) {
    if (list.isEmpty) continue;

    if (isFirstLoad) {
      // En la primera carga, solo guardamos el ID de la última notif. existente
      // para no disparar alertas de mensajes viejos.
      lastSeenId = Notificacion.fromMap(list.last).id;
      isFirstLoad = false;
      continue;
    }

    final last = Notificacion.fromMap(list.last);
    
    // Solo notificar si el ID es nuevo (notificación realmente recién llegada)
    if (last.id != lastSeenId) {
      lastSeenId = last.id;
      yield last;
    }
  }
});

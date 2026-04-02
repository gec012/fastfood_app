import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/storage_service.dart';

/// Provee el cliente de Supabase a toda la app.
/// Se usa así: ref.read(supabaseProvider)
/// Es el equivalente al EntityManager de Spring o
/// al $db de Laravel — el acceso central a la base de datos.
final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Provider del servicio de storage
final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(ref.read(supabaseProvider)),
);

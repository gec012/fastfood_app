import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client;

  AuthRepositoryImpl(this._client);

  @override
  Future<Usuario?> login(String email, String password) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) return null;
    return _getUsuarioFromProfile(response.user!.id, response.user!.email!);
  }

  @override
  Future<Usuario?> register({
    required String email,
    required String password,
    required String nombre,
    String rol = 'cliente',
    String? telefono,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'nombre': nombre},
    );
    if (response.user == null) return null;

    // El perfil se suele crear vía Trigger en Supabase, 
    // pero si no, lo aseguramos aquí.
    try {
      await _client.from('profiles').upsert({
        'id': response.user!.id,
        'nombre': nombre,
        'rol': rol,
        'telefono': telefono,
        'email': email,
      });
    } catch (_) {
      // Ignorar si ya existe (ej. por trigger)
    }

    return Usuario(
      id: response.user!.id,
      email: email,
      nombre: nombre,
      rol: rol,
      telefono: telefono,
    );
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  @override
  Future<Usuario?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _getUsuarioFromProfile(user.id, user.email!);
  }

  @override
  Stream<Usuario?> authStateChanges() {
    return _client.auth.onAuthStateChange.asyncMap((data) async {
      final user = data.session?.user;
      if (user == null) return null;
      return _getUsuarioFromProfile(user.id, user.email!);
    });
  }

  Future<Usuario?> _getUsuarioFromProfile(String id, String email) async {
    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();
    
    if (profile == null) return null;

    return Usuario(
      id: id,
      email: email,
      nombre: profile['nombre'] ?? '',
      rol: profile['rol'] ?? 'cliente',
      telefono: profile['telefono'],
    );
  }
}

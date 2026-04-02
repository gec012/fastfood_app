import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/direccion.dart';
import '../../domain/repositories/direccion_repository.dart';

class DireccionRepositoryImpl implements DireccionRepository {
  final SupabaseClient _supabase;
  DireccionRepositoryImpl(this._supabase);

  @override
  Future<List<Direccion>> getDirecciones(String userId) async {
    final res = await _supabase
        .from('direcciones')
        .select('*')
        .eq('user_id', userId)
        .order('es_principal', ascending: false);
    
    return (res as List).map((map) => Direccion.fromMap(map)).toList();
  }

  @override
  Future<void> agregarDireccion({
    required String userId,
    required String calle,
    required String numero,
    required String ciudad,
    bool esPrincipal = false,
  }) async {
    // Verificar si ya existe esta dirección para el usuario
    final existente = await _supabase
        .from('direcciones')
        .select('id')
        .eq('user_id', userId)
        .eq('calle', calle)
        .eq('numero', numero)
        .eq('ciudad', ciudad)
        .maybeSingle();

    if (existente != null) {
      // Si ya existe y queremos que sea principal, actualizamos es_principal
      if (esPrincipal) {
        await marcarPrincipal(existente['id'], userId);
      }
      return;
    }

    if (esPrincipal) {
      // Quitar principal de otras
      await _supabase
          .from('direcciones')
          .update({'es_principal': false})
          .eq('user_id', userId);
    }

    await _supabase.from('direcciones').insert({
      'user_id': userId,
      'calle': calle,
      'numero': numero,
      'ciudad': ciudad,
      'es_principal': esPrincipal,
    });
  }

  @override
  Future<void> eliminarDireccion(String id) async {
    await _supabase.from('direcciones').delete().eq('id', id);
  }

  @override
  Future<void> marcarPrincipal(String id, String userId) async {
    // Quitar principal de todas del usuario
    await _supabase
        .from('direcciones')
        .update({'es_principal': false})
        .eq('user_id', userId);
    
    // Marcar esta como principal
    await _supabase
        .from('direcciones')
        .update({'es_principal': true})
        .eq('id', id);
  }

  @override
  Future<String> obtenerOCrearDireccion({
    required String userId,
    required String calle,
    required String numero,
    required String ciudad,
  }) async {
    final existente = await _supabase
        .from('direcciones')
        .select('id')
        .eq('user_id', userId)
        .eq('calle', calle)
        .eq('numero', numero)
        .eq('ciudad', ciudad)
        .maybeSingle();

    if (existente != null) return existente['id'];

    final nueva = await _supabase
        .from('direcciones')
        .insert({
          'user_id': userId,
          'calle':   calle,
          'numero':  numero,
          'ciudad':  ciudad,
        })
        .select()
        .single();

    return nueva['id'];
  }

  @override
  Stream<List<Direccion>> watchDirecciones(String userId) {
    return _supabase
        .from('direcciones')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('es_principal', ascending: false)
        .map((list) => list.map((map) => Direccion.fromMap(map)).toList());
  }
}

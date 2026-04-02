import 'package:supabase_flutter/supabase_flutter.dart';

/// Verifica si el usuario está logueado
bool get estaLogueado =>
    Supabase.instance.client.auth.currentSession != null;

/// Verifica si el usuario tiene rol de restaurante
Future<bool> esAdmin() async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return false;

  try {
    final perfil = await Supabase.instance.client
        .from('profiles')
        .select('rol')
        .eq('id', userId)
        .maybeSingle();

    return perfil?['rol'] == 'restaurante';
  } catch (e) {
    return false;
  }
}

/// Verifica si el usuario es super_admin
Future<bool> esSuperAdmin() async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return false;

  try {
    final perfil = await Supabase.instance.client
        .from('profiles')
        .select('rol')
        .eq('id', userId)
        .maybeSingle();

    return perfil?['rol'] == 'super_admin';
  } catch (e) {
    return false;
  }
}

/// Verifica si el usuario es cliente (o no está logueado)
Future<bool> esCliente() async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return true; // sin login = tratamos como cliente

  try {
    final perfil = await Supabase.instance.client
        .from('profiles')
        .select('rol')
        .eq('id', userId)
        .maybeSingle();

    final rol = perfil?['rol'];
    return rol != 'restaurante' && rol != 'super_admin';
  } catch (e) {
    return true;
  }
}


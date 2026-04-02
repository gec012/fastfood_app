import 'package:flutter/foundation.dart';

/// AppConstants centraliza todos los valores fijos de la app.
/// Evita tener strings y URLs esparcidas por todo el código.
/// Si algo cambia, lo cambiás en un solo lugar.
class AppConstants {
  // ── Supabase ────────────────────────────────────────────
  // Credenciales de conexión a la base de datos.
  // Las completamos cuando levantemos Supabase con Docker.
  static const supabaseUrl = kIsWeb 
    ? 'http://localhost:8000' 
    : 'http://192.168.0.195:8000';
static const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyAgCiAgICAicm9sZSI6ICJhbm9uIiwKICAgICJpc3MiOiAic3VwYWJhc2UtZGVtbyIsCiAgICAiaWF0IjogMTY0MTc2OTIwMCwKICAgICJleHAiOiAxNzk5NTM1NjAwCn0.dc_X5iR_VP_qT0zsiyj_I_OZ2T9FtRU2BBNWN8Bu4GE';

  // ── Rutas de navegación ─────────────────────────────────
  // Centralizamos las rutas para no escribir strings
  // directamente en los widgets.
  // Uso: context.go(AppConstants.homeRoute)
  static const splashRoute      = '/';
  static const loginRoute       = '/login';
  static const registerRoute    = '/register';
  static const homeRoute        = '/home';
  static const restauranteRoute = '/restaurante/:id'; // :id = parámetro dinámico
  static const carritoRoute     = '/carrito';
  static const pedidoRoute      = '/pedido/:id';
  static const perfilRoute      = '/perfil';
  static const adminRoute       = '/admin';
  static const adminPedidoRoute = '/admin/pedido/:id';
}
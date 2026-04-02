import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';

import 'core/providers/notification_provider.dart';

/// Punto de entrada de la app.
/// Inicializa Supabase antes de correr Flutter.
void main() async {
  // Necesario cuando usás código async antes de runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Supabase con las credenciales locales
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: FastFoodApp()));
}

/// Widget raíz — configura tema y navegación
class FastFoodApp extends StatelessWidget {
  const FastFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FastFood',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      builder: (context, child) {
        // Envolvemos toda la app para escuchar notificaciones globales
        return _NotificationListener(child: child!);
      },
    );
  }
}

/// Widget interno para escuchar cambios en el provider de notificaciones
class _NotificationListener extends ConsumerWidget {
  final Widget child;
  const _NotificationListener({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escuchamos el stream de notificaciones
    ref.listen(notificationUpdatesProvider, (previous, next) {
      next.whenData((notif) {
        // Mostramos el SnackBar (las validaciones de tiempo están en el provider)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notif.titulo,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white)),
                Text(notif.mensaje,
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
            backgroundColor: const Color(0xFFFF6933),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      });
    });

    return child;
  }
}

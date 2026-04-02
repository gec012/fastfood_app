import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Pantalla que se muestra tras el registro del restaurante
/// mientras esperan la aprobación del Super Admin.
class PendingApprovalScreen extends StatelessWidget {
  final String? motivoRechazo;

  const PendingApprovalScreen({super.key, this.motivoRechazo});

  @override
  Widget build(BuildContext context) {
    final rechazado = motivoRechazo != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ícono principal
              Container(
                width:  120,
                height: 120,
                decoration: BoxDecoration(
                  color: rechazado
                      ? Colors.red.shade50
                      : const Color(0xFFFF6933).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  rechazado ? Icons.cancel_outlined : Icons.hourglass_top_rounded,
                  size:  56,
                  color: rechazado ? Colors.red : const Color(0xFFFF6933),
                ),
              ),

              const SizedBox(height: 32),

              Text(
                rechazado ? 'Solicitud rechazada' : 'Solicitud enviada',
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              Text(
                rechazado
                    ? 'Lo sentimos, tu solicitud no fue aprobada.'
                    : '¡Gracias por registrarte! Nuestro equipo está revisando tu solicitud.',
                style: const TextStyle(fontSize: 15, color: Colors.grey),
                textAlign: TextAlign.center,
              ),

              // Motivo de rechazo
              if (rechazado && motivoRechazo!.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color:        Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Motivo:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        motivoRechazo!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],

              // Steps — solo para pendiente
              if (!rechazado) ...[
                const SizedBox(height: 32),
                _StepItem(
                  numero: '1',
                  texto: 'Formulario enviado',
                  completado: true,
                ),
                const SizedBox(height: 12),
                _StepItem(
                  numero: '2',
                  texto: 'Revisión del equipo (1-2 días hábiles)',
                  completado: false,
                ),
                const SizedBox(height: 12),
                _StepItem(
                  numero: '3',
                  texto: 'Aprobación y acceso al panel',
                  completado: false,
                ),
              ],

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Verificar estado'),
                  onPressed: () {
                    // Recarga la pantalla volviendo al admin (el router redirigirá)
                    context.go('/admin');
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: Color(0xFFFF6933)),
                    foregroundColor: const Color(0xFFFF6933),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextButton(
                onPressed: () async {
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) context.go('/login');
                },
                child: const Text(
                  'Cerrar sesión',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String numero;
  final String texto;
  final bool   completado;

  const _StepItem({
    required this.numero,
    required this.texto,
    required this.completado,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width:  32,
          height: 32,
          decoration: BoxDecoration(
            color: completado
                ? const Color(0xFFFF6933)
                : const Color(0xFFFF6933).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: completado
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text(
                    numero,
                    style: const TextStyle(
                        color: Color(0xFFFF6933),
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(
              color: completado ? Colors.black87 : Colors.grey,
              fontWeight: completado ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

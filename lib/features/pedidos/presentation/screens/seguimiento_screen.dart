import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../restaurantes/presentation/widgets/resena_dialog.dart';
import '../providers/pedidos_provider.dart';

class SeguimientoScreen extends ConsumerWidget {
  final String pedidoId;
  const SeguimientoScreen({super.key, required this.pedidoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPedido = ref.watch(pedidoStreamProvider(pedidoId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Tu pedido'),
        backgroundColor: Colors.white,
      ),
      body: asyncPedido.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6933)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (pedido) {
          final estado = pedido.estado;

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 12),

                // Ícono de estado
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    color:  _colorEstado(estado).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _iconoEstado(estado),
                    color: _colorEstado(estado),
                    size: 44,
                  ),
                ),

                const SizedBox(height: 20),

                // Título del estado
                Text(
                  _tituloEstado(estado),
                  style: const TextStyle(
                    fontSize:   22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                // ID del pedido
                Text(
                  'ID: ${pedidoId.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                const SizedBox(height: 6),

                // Descripción
                Text(
                  _descripcionEstado(estado),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),

                // Badge en vivo
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Actualización en tiempo real',
                      style: TextStyle(color: Colors.green, fontSize: 11),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Pasos del pedido
                _PasoSeguimiento(
                  icon:   Icons.check_circle,
                  label:  'Pedido confirmado',
                  activo: true,
                ),
                _PasoSeguimiento(
                  icon:   Icons.restaurant,
                  label:  'Preparando',
                  activo: _pasoActivo(estado, 'preparando'),
                ),
                _PasoSeguimiento(
                  icon:   Icons.delivery_dining,
                  label:  'En camino',
                  activo: _pasoActivo(estado, 'enviado'),
                ),
                _PasoSeguimiento(
                  icon:   Icons.home,
                  label:  'Entregado',
                  activo: _pasoActivo(estado, 'entregado'),
                ),

                const Spacer(),

                // SECCIÓN DE ACCIONES
                if (estado == 'entregado') ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => ResenaDialog(
                            pedidoId:      pedidoId,
                            restauranteId: pedido.restauranteId,
                          ),
                        );
                      },
                      icon:  const Icon(Icons.star_outline_rounded),
                      label: const Text('Calificar mi pedido'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6933),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Botón volver
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go('/home'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Volver al inicio'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Determina si un paso está activo según el estado actual
  bool _pasoActivo(String estadoActual, String paso) {
    const orden = [
      'pendiente_pago',
      'pagado',
      'preparando',
      'enviado',
      'entregado',
    ];
    final indexActual = orden.indexOf(estadoActual);
    final indexPaso   = orden.indexOf(paso);
    if (indexActual == -1 || indexPaso == -1) return false;
    return indexActual >= indexPaso;
  }

  IconData _iconoEstado(String estado) {
    switch (estado) {
      case 'pendiente_pago': return Icons.access_time;
      case 'pagado':         return Icons.check_circle_outline;
      case 'preparando':     return Icons.restaurant;
      case 'enviado':        return Icons.delivery_dining;
      case 'entregado':      return Icons.check_circle;
      case 'cancelado':      return Icons.cancel;
      default:               return Icons.access_time;
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente_pago': return Colors.orange;
      case 'pagado':         return Colors.blue;
      case 'preparando':     return Colors.purple;
      case 'enviado':        return Colors.teal;
      case 'entregado':      return Colors.green;
      case 'cancelado':      return Colors.red;
      default:               return Colors.orange;
    }
  }

  String _tituloEstado(String estado) {
    switch (estado) {
      case 'pendiente_pago': return 'Pendiente de pago';
      case 'pagado':         return 'Pago confirmado';
      case 'preparando':     return 'Preparando tu pedido';
      case 'enviado':        return 'En camino';
      case 'entregado':      return '¡Entregado!';
      case 'cancelado':      return 'Pedido cancelado';
      default:               return 'Procesando...';
    }
  }

  String _descripcionEstado(String estado) {
    switch (estado) {
      case 'pendiente_pago': return 'Esperando confirmación del pago';
      case 'pagado':         return 'El restaurante recibió tu pedido';
      case 'preparando':     return 'El restaurante está preparando tu pedido';
      case 'enviado':        return 'Tu pedido está en camino. ¡Ya casi llega!';
      case 'entregado':      return '¡Tu pedido fue entregado. Buen provecho!';
      case 'cancelado':      return 'Tu pedido fue cancelado';
      default:               return 'Tu pedido fue recibido';
    }
  }
}

/// Widget de paso en el seguimiento
class _PasoSeguimiento extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     activo;

  const _PasoSeguimiento({
    required this.icon,
    required this.label,
    required this.activo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            icon,
            color: activo ? const Color(0xFFFF6933) : Colors.grey.shade300,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color:      activo ? Colors.black : Colors.grey,
              fontWeight: activo ? FontWeight.bold : FontWeight.normal,
              fontSize:   15,
            ),
          ),
          if (activo) ...[
            const Spacer(),
            const Icon(Icons.check, color: Color(0xFFFF6933), size: 16),
          ],
        ],
      ),
    );
  }
}
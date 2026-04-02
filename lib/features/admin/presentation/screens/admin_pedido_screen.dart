import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../pedidos/domain/entities/pedido.dart';
import '../providers/admin_provider.dart';

class AdminPedidoScreen extends ConsumerWidget {
  final String pedidoId;
  const AdminPedidoScreen({super.key, required this.pedidoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPedido = ref.watch(adminPedidoDetalleProvider(pedidoId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text('Pedido #${pedidoId.substring(0, 8).toUpperCase()}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: asyncPedido.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6933)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (pedido) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Estado actual
                    Container(
                      width:   double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        const Color(0xFFFF6933).withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFF6933).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Estado actual',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          _EstadoBadge(estado: pedido.estado),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Fecha y hora
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          'Recibido: ${pedido.createdAt.day.toString().padLeft(2, '0')}/${pedido.createdAt.month.toString().padLeft(2, '0')}/${pedido.createdAt.year} ${pedido.createdAt.hour.toString().padLeft(2, '0')}:${pedido.createdAt.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Dirección de entrega
                    const Text('Dirección de entrega',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      width:   double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Color(0xFFFF6933)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              pedido.direccionCompleta ?? 'Dirección no especificada',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Método de pago
                    const Text('Método de pago',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      width:   double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _iconoMetodoPago(pedido.metodoPago ?? ''),
                            color: const Color(0xFFFF6933)
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _nombreMetodoPago(pedido.metodoPago ?? ''),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Items del pedido
                    const Text('Productos',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color:        Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          ...pedido.items.map((item) => ListTile(
                            leading: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color:        const Color(0xFFFF6933).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.fastfood,
                                  color: Color(0xFFFF6933), size: 20),
                            ),
                            title: Text(item.productoNombre),
                            subtitle: Text('Cant: ${item.cantidad}'),
                            trailing: Text(
                              '\$${item.subtotal.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          )),
                          const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total',
                                    style: TextStyle(fontWeight: FontWeight.bold)),
                                Text(
                                  '\$${pedido.total.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:      Color(0xFFFF6933),
                                    fontSize:   18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Cambiar estado
                    const Text('Cambiar estado',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // Botones de acción según estado actual
            _BotonesAccion(
              pedido: pedido,
              onCambiarEstado: (nuevoEstado) async {
                await ref
                    .read(pedidoRepositoryProvider)
                    .cambiarEstado(pedidoId, nuevoEstado);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:         Text('Estado actualizado: ${nuevoEstado.replaceFirst('_', ' ')}'),
                      backgroundColor: const Color(0xFFFF6933),
                      duration:        const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
  String _nombreMetodoPago(String metodo) {
    switch (metodo) {
      case 'mercadopago': return 'MercadoPago';
      case 'transferencia': return 'Transferencia bancaria';
      case 'efectivo': return 'Efectivo';
      default: return metodo.isEmpty ? 'No especificado' : metodo;
    }
  }

  IconData _iconoMetodoPago(String metodo) {
    switch (metodo) {
      case 'mercadopago': return Icons.account_balance_wallet_rounded;
      case 'transferencia': return Icons.account_balance_rounded;
      case 'efectivo': return Icons.attach_money_rounded;
      default: return Icons.payment_rounded;
    }
  }
}

/// Botones de acción según el estado actual del pedido
class _BotonesAccion extends StatelessWidget {
  final Pedido   pedido;
  final Function(String) onCambiarEstado;

  const _BotonesAccion({
    required this.pedido,
    required this.onCambiarEstado,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color:   Colors.white,
      child: Column(
        children: [
          // Marcar como pagado (si es en efectivo, transferencia, o fallo webhook MP)
          if (pedido.estado == 'pendiente_pago')
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _boton('Marcar como pagado', Icons.attach_money, Colors.blue,
                  () => onCambiarEstado('pagado')),
            ),

          // Aceptar pedido
          if (pedido.estado == 'pendiente' || pedido.estado == 'pendiente_pago' || pedido.estado == 'pagado')
            _boton('Aceptar y preparar', Icons.check_circle, Colors.green,
                () => onCambiarEstado('preparando')),

          // Marcar listo para envío
          if (pedido.estado == 'preparando')
            _boton('Marcar como enviado', Icons.delivery_dining, Colors.teal,
                () => onCambiarEstado('enviado')),

          // Marcar entregado
          if (pedido.estado == 'enviado')
            _boton('Confirmar entrega', Icons.home, Colors.green,
                () => onCambiarEstado('entregado')),

          // Cancelar
          if (pedido.estado != 'entregado' && pedido.estado != 'cancelado')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _boton('Cancelar pedido', Icons.cancel, Colors.red,
                  () => onCambiarEstado('cancelado'),
                  outlined: true),
            ),
        ],
      ),
    );
  }

  Widget _boton(String label, IconData icon, Color color,
      VoidCallback onTap, {bool outlined = false}) {
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onTap,
              icon:  Icon(icon, color: color),
              label: Text(label, style: TextStyle(color: color)),
              style: OutlinedButton.styleFrom(
                side:    BorderSide(color: color),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape:   RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onTap,
              icon:  Icon(icon),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
    );
  }
}

/// Badge de estado
class _EstadoBadge extends StatelessWidget {
  final String estado;
  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(),
        style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Color _color() {
    switch (estado) {
      case 'pendiente_pago': return Colors.orange;
      case 'pagado':         return Colors.blue;
      case 'preparando':     return Colors.purple;
      case 'enviado':        return Colors.teal;
      case 'entregado':      return Colors.green;
      case 'cancelado':      return Colors.red;
      default:               return Colors.grey;
    }
  }

  String _label() {
    switch (estado) {
      case 'pendiente_pago': return 'Pendiente pago';
      case 'pagado':         return 'Pagado';
      case 'preparando':     return 'Preparando';
      case 'enviado':        return 'En camino';
      case 'entregado':      return 'Entregado';
      case 'cancelado':      return 'Cancelado';
      default:               return estado;
    }
  }
}
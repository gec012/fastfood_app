import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/historial_provider.dart';
import '../../domain/entities/pedido.dart';
import '../../../restaurantes/presentation/providers/resenas_provider.dart';
import '../../../restaurantes/presentation/widgets/resena_dialog.dart';

class HistorialScreen extends ConsumerWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHistorial = ref.watch(historialProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Mis pedidos'),
        backgroundColor: Colors.white,
      ),
      body: asyncHistorial.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6933)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (pedidos) {
          if (pedidos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined,
                      size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No tenés pedidos todavía',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    child: const FittedBox(child: Text('Pedir ahora')),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:   const EdgeInsets.all(16),
            itemCount: pedidos.length,
            itemBuilder: (context, index) {
              return _PedidoHistorialCard(pedido: pedidos[index]);
            },
          );
        },
      ),
    );
  }
}

class _PedidoHistorialCard extends StatelessWidget {
  final Pedido pedido;
  const _PedidoHistorialCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _colorEstado(pedido.estado).withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pedido.restauranteNombre ?? 'Restaurante',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '#${pedido.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatFecha(pedido.createdAt),
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${pedido.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize:   18,
                        color:      Color(0xFFFF6933),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _EstadoBadge(estado: pedido.estado),
                  ],
                ),
              ],
            ),
          ),

          // Items
          if (pedido.items.isNotEmpty)
            Container(
              width:   double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                pedido.items
                    .map((i) => '${i.cantidad}x ${i.productoNombre}')
                    .join(' · '),
                style: const TextStyle(color: Colors.grey, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // Botones de acción
          if (pedido.estado == 'entregado')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Consumer(
                builder: (context, ref, child) {
                  final yaCalificoAsync = ref.watch(yaCalificoProvider(pedido.id));
                  final yaCalifico = yaCalificoAsync.valueOrNull ?? true; // Asumimos true mientras carga para evitar parpadeos confusos

                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.go('/home'),
                          style: OutlinedButton.styleFrom(
                            side:            const BorderSide(color: Color(0xFFFF6933)),
                            foregroundColor: const Color(0xFFFF6933),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const FittedBox(child: Text('Volver a pedir')),
                        ),
                      ),
                      if (!yaCalifico) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              ResenaDialog.show(
                                context, 
                                pedidoId: pedido.id, 
                                restauranteId: pedido.restauranteId,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6933),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const FittedBox(child: Text('Calificar')),
                          ),
                        ),
                      ],
                    ],
                  );
                }
              ),
            ),

          // Botón ver seguimiento si está activo
          if (pedido.estado != 'entregado' && pedido.estado != 'cancelado')
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.push('/pedido/${pedido.id}'),
                  child: const FittedBox(child: Text('Ver seguimiento')),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  Color _colorEstado(String estado) {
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
}

class _EstadoBadge extends StatelessWidget {
  final String estado;
  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(),
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.bold),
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

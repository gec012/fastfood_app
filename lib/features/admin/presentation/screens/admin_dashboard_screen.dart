import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/admin_provider.dart';
import '../../../pedidos/domain/entities/pedido.dart';
import 'pending_approval_screen.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPedidos    = ref.watch(adminPedidosProvider);
    final asyncRestInfo   = ref.watch(miRestauranteInfoProvider);

    // Primero verificar el estado del restaurante
    return asyncRestInfo.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFFF6933))),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (info) {
        final estado        = info?['estado'] as String? ?? 'aprobado';
        final motivoRechazo = info?['motivo_rechazo'] as String?;

        // Si no está aprobado, mostrar pantalla de bloqueo
        if (estado != 'aprobado') {
          return PendingApprovalScreen(
            motivoRechazo: estado == 'rechazado' ? motivoRechazo : null,
          );
        }

        // ── Dashboard normal (solo para aprobados) ──────────────
        return _DashboardContent(asyncPedidos: asyncPedidos);
      },
    );
  }
}

/// El contenido real del dashboard (solo visible para aprobados)
class _DashboardContent extends ConsumerWidget {
  final AsyncValue<List<Pedido>> asyncPedidos;
  const _DashboardContent({required this.asyncPedidos});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F6F5),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6933).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.restaurant, color: Color(0xFFFF6933)),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'FastFood Admin',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Recargar pedidos',
              onPressed: () => ref.refresh(adminPedidosProvider),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              // [popup menu logic stays same...]
              onSelected: (value) async {
                switch (value) {
                  case 'edit': context.push('/admin/editar-restaurante'); break;
                  case 'menu': context.push('/admin/menu'); break;
                  case 'metricas': context.push('/admin/metricas'); break;
                  case 'promociones': context.push('/admin/promociones'); break;
                  case 'profile': context.push('/perfil'); break;
                  case 'logout':
                    await Supabase.instance.client.auth.signOut();
                    if (context.mounted) context.go('/login');
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Editar restaurante'), contentPadding: EdgeInsets.zero, dense: true)),
                const PopupMenuItem(value: 'menu', child: ListTile(leading: Icon(Icons.restaurant_menu), title: Text('Gestionar menú'), contentPadding: EdgeInsets.zero, dense: true)),
                const PopupMenuItem(value: 'metricas', child: ListTile(leading: Icon(Icons.analytics_outlined), title: Text('Métricas de ventas'), contentPadding: EdgeInsets.zero, dense: true)),
                const PopupMenuItem(value: 'promociones', child: ListTile(leading: Icon(Icons.sell_outlined), title: Text('Promociones y Ofertas'), contentPadding: EdgeInsets.zero, dense: true)),
                const PopupMenuItem(value: 'profile', child: ListTile(leading: Icon(Icons.person_outline), title: Text('Mi perfil'), contentPadding: EdgeInsets.zero, dense: true)),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'logout', child: ListTile(leading: Icon(Icons.logout, color: Colors.red), title: Text('Cerrar sesión', style: TextStyle(color: Colors.red)), contentPadding: EdgeInsets.zero, dense: true)),
              ],
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Color(0xFFFF6933),
            labelColor: Color(0xFFFF6933),
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Activos'),
              Tab(text: 'Historial'),
            ],
          ),
        ),
        body: asyncPedidos.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFFFF6933)),
          ),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (pedidos) {
            final activos = pedidos.where((p) => 
              p.estado != 'entregado' && p.estado != 'cancelado').toList();
            final historial = pedidos.where((p) => 
              p.estado == 'entregado' || p.estado == 'cancelado').toList();

            return TabBarView(
              children: [
                _PedidosView(pedidos: activos, esActivo: true),
                _PedidosView(pedidos: historial, esActivo: false),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PedidosView extends StatelessWidget {
  final List<Pedido> pedidos;
  final bool esActivo;

  const _PedidosView({required this.pedidos, required this.esActivo});

  @override
  Widget build(BuildContext context) {
    if (pedidos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(esActivo ? Icons.receipt_long_outlined : Icons.history,
                size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(esActivo ? 'No hay pedidos activos' : 'El historial está vacío',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    // Diferenciar procesamiento para Activos vs Historial
    if (esActivo) {
      final nuevos     = pedidos.where((p) => ['pendiente', 'pendiente_pago', 'pagado'].contains(p.estado)).toList();
      final preparando = pedidos.where((p) => p.estado == 'preparando').toList();
      final enviando   = pedidos.where((p) => p.estado == 'enviado').toList();

      return Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // Resumen de estados
            Row(
              children: [
                _ResumenCard(label: 'Nuevos', valor: nuevos.length, color: Colors.orange),
                const SizedBox(width: 8),
                _ResumenCard(label: 'Preparando', valor: preparando.length, color: Colors.purple),
                const SizedBox(width: 8),
                _ResumenCard(label: 'En camino', valor: enviando.length, color: Colors.teal),
              ],
            ),
            const SizedBox(height: 24),
            
            if (nuevos.isNotEmpty) ...[
              _buildHeader('Nuevos pedidos', Colors.orange),
              ...nuevos.map((p) => _PedidoCard(pedido: p, onTap: () => context.push('/admin/pedido/${p.id}'))),
              const SizedBox(height: 16),
            ],
            
            if (preparando.isNotEmpty) ...[
              _buildHeader('En preparación', Colors.purple),
              ...preparando.map((p) => _PedidoCard(pedido: p, onTap: () => context.push('/admin/pedido/${p.id}'))),
              const SizedBox(height: 16),
            ],

            if (enviando.isNotEmpty) ...[
              _buildHeader('En camino', Colors.teal),
              ...enviando.map((p) => _PedidoCard(pedido: p, onTap: () => context.push('/admin/pedido/${p.id}'))),
              const SizedBox(height: 16),
            ],
          ],
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: pedidos.length,
        itemBuilder: (context, index) {
          return _PedidoCard(
            pedido: pedidos[index],
            onTap: () => context.push('/admin/pedido/${pedidos[index].id}'),
          );
        },
      ),
    );
  }

  Widget _buildHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Row(
        children: [
          Container(width: 4, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }
}

/// Card de resumen en el header
class _ResumenCard extends StatelessWidget {
  final String label;
  final int    valor;
  final Color  color;

  const _ResumenCard({
    required this.label,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding:    const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                  color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '$valor',
              style: TextStyle(
                  color:      color,
                  fontSize:   24,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de pedido en la lista
class _PedidoCard extends StatelessWidget {
  final Pedido    pedido;
  final VoidCallback onTap;

  const _PedidoCard({required this.pedido, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin:  const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _colorEstado(pedido.estado).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            // Header del pedido
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '#${pedido.id.substring(0, 8).toUpperCase()}',
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.access_time, size: 10, color: Colors.grey.withValues(alpha: 0.6)),
                          const SizedBox(width: 2),
                          Text(
                            '${pedido.createdAt.hour.toString().padLeft(2, '0')}:${pedido.createdAt.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: Colors.grey.withValues(alpha: 0.8),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const Text('Cliente',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${pedido.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color:      Color(0xFFFF6933),
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      _EstadoBadge(estado: pedido.estado),
                    ],
                  ),
                ],
              ),
            ),

            // Items del pedido
            if (pedido.items.isNotEmpty)
              Container(
                width:   double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color:        const Color(0xFFFF6933).withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(12)),
                ),
                child: Text(
                  pedido.items
                      .map((i) => '${i.cantidad}x ${i.productoNombre}')
                      .join(', '),
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente':      return Colors.orange;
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

/// Badge de estado del pedido
class _EstadoBadge extends StatelessWidget {
  final String estado;
  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    final color = _color();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label(),
        style: TextStyle(
            color:      color,
            fontSize:   10,
            fontWeight: FontWeight.bold),
      ),
    );
  }

  Color _color() {
    switch (estado) {
      case 'pendiente':      return Colors.orange;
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
      case 'pendiente':      return 'Pendiente';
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
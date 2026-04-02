import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../pedidos/presentation/providers/pedidos_activos_provider.dart';
import '../../../pedidos/domain/entities/pedido.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F6F5),
        appBar: AppBar(title: const Text('Mi Perfil')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_outline, size: 80, color: Colors.grey),
                  const SizedBox(height: 24),
                  const Text(
                    'Iniciá sesión para ver tu perfil',
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Colors.black87
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Podrás ver tus pedidos, direcciones y gestionar tu cuenta.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => context.push('/login'),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const FittedBox(
                        child: Text(
                          'Iniciar sesión',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => context.push('/register'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFF6933), width: 1.5),
                        foregroundColor: const Color(0xFFFF6933),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const FittedBox(
                        child: Text(
                          'Crear cuenta',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final email  = session.user.email ?? '';
    final nombre = session.user.userMetadata?['nombre'] ?? 'Usuario';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header del perfil
            Container(
              width:   double.infinity,
              padding: const EdgeInsets.all(24),
              color:   Colors.white,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: const Color(0xFFFF6933).withValues(alpha: 0.1),
                    child: Text(
                      nombre.toString()[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize:   36,
                        fontWeight: FontWeight.bold,
                        color:      Color(0xFFFF6933),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    nombre.toString(),
                    style: const TextStyle(
                      fontSize:   20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(email, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Pedidos en curso
            const _PedidosActivosSection(),

            const SizedBox(height: 16),

            // Opciones principales
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                   _OpcionItem(
                    icon:  Icons.location_on_outlined,
                    label: 'Mis direcciones',
                    onTap: () => context.push('/perfil/direcciones'),
                  ),
                  const SizedBox(height: 8),
                  _OpcionItem(
                    icon:  Icons.receipt_long_outlined,
                    label: 'Historial de pedidos',
                    onTap: () => context.push('/historial'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Cerrar sesión
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Supabase.instance.client.auth.signOut();
                    if (context.mounted) context.go('/home');
                  },
                  icon:  const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Cerrar sesión',
                      style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side:    const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape:   RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// Sección de pedidos que están siendo procesados
class _PedidosActivosSection extends ConsumerWidget {
  const _PedidosActivosSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPedidos = ref.watch(pedidosActivosProvider);

    return asyncPedidos.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (pedidos) {
        if (pedidos.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                'Pedidos en curso',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: pedidos.length,
                itemBuilder: (context, index) {
                  final pedido = pedidos[index];
                  return _PedidoActivoCard(pedido: pedido);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PedidoActivoCard extends StatelessWidget {
  final Pedido pedido;
  const _PedidoActivoCard({required this.pedido});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/pedido/${pedido.id}'),
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 12, bottom: 8, top: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    pedido.restauranteNombre ?? 'Restaurante',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _EstadoMiniBadge(estado: pedido.estado),
              ],
            ),
            const Spacer(),
            Text(
              '${pedido.items.length} productos · \$${pedido.total.toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Text(
                  'Ver seguimiento',
                  style: TextStyle(
                    color: Color(0xFFFF6933),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Icon(Icons.chevron_right, size: 16, color: Color(0xFFFF6933)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoMiniBadge extends StatelessWidget {
  final String estado;
  const _EstadoMiniBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (estado) {
      case 'pendiente_pago': color = Colors.orange; label = 'Pendiente'; break;
      case 'pagado':         color = Colors.blue; label = 'Pagado'; break;
      case 'preparando':     color = Colors.purple; label = 'Cocina'; break;
      case 'enviado':        color = Colors.teal; label = 'En camino'; break;
      default:               color = Colors.grey; label = estado;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// Widget reutilizable para opciones del perfil
class _OpcionItem extends StatelessWidget {
  final IconData   icon;
  final String     label;
  final VoidCallback onTap;

  const _OpcionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:    const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFFF6933)),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
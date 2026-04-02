import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/super_admin_provider.dart';

/// Panel del Super Admin para gestionar solicitudes de restaurantes.
/// Muestra tabs: Pendientes / Aprobados / Rechazados
class SuperAdminDashboardScreen extends ConsumerStatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  ConsumerState<SuperAdminDashboardScreen> createState() =>
      _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState
    extends ConsumerState<SuperAdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6933).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.verified_user, color: Color(0xFFFF6933)),
            ),
            const SizedBox(width: 8),
            const Text('Super Admin',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon:    const Icon(Icons.refresh),
            tooltip: 'Recargar',
            onPressed: () {
              ref.invalidate(superAdminRestaurantesProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFFF6933),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFFF6933),
          tabs: const [
            Tab(text: 'Pendientes'),
            Tab(text: 'Aprobados'),
            Tab(text: 'Rechazados'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _RestaurantesList(estado: 'pendiente', ref: ref),
          _RestaurantesList(estado: 'aprobado',  ref: ref),
          _RestaurantesList(estado: 'rechazado', ref: ref),
        ],
      ),
    );
  }
}

/// Lista de restaurantes por estado
class _RestaurantesList extends StatelessWidget {
  final String       estado;
  final WidgetRef    ref;

  const _RestaurantesList({required this.estado, required this.ref});

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(superAdminRestaurantesProvider(estado));

    return asyncData.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6933))),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (lista) {
        if (lista.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  estado == 'pendiente'
                      ? Icons.hourglass_empty
                      : estado == 'aprobado'
                          ? Icons.check_circle_outline
                          : Icons.cancel_outlined,
                  size:  56,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 12),
                Text(
                  'No hay restaurantes ${_label()}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding:   const EdgeInsets.all(16),
          itemCount: lista.length,
          itemBuilder: (context, index) {
            final rest = lista[index];
            return _RestauranteCard(
              restaurante: rest,
              onTap: () => context.push(
                  '/super-admin/restaurante/${rest.id}'),
            );
          },
        );
      },
    );
  }

  String _label() {
    switch (estado) {
      case 'pendiente':  return 'pendientes';
      case 'aprobado':   return 'aprobados';
      case 'rechazado':  return 'rechazados';
      default:           return '';
    }
  }
}

/// Card de restaurante en el panel super admin
class _RestauranteCard extends StatelessWidget {
  final RestauranteResumen restaurante;
  final VoidCallback       onTap;

  const _RestauranteCard({required this.restaurante, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = _colorEstado(restaurante.estado);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin:      const EdgeInsets.only(bottom: 12),
        padding:     const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset:     const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Imagen / placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: restaurante.imagenUrl != null
                  ? Image.network(
                      restaurante.imagenUrl!,
                      width:  56,
                      height: 56,
                      fit:    BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurante.nombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  if (restaurante.categoria != null)
                    Text(
                      restaurante.categoria!,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                  if (restaurante.estado == 'rechazado' &&
                      restaurante.motivoRechazo != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Motivo: ${restaurante.motivoRechazo}',
                      style: const TextStyle(
                          color: Colors.red,
                          fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // Badge estado
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:        color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _etiquetaEstado(restaurante.estado),
                style: TextStyle(
                    color:      color,
                    fontSize:   11,
                    fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        width:  56,
        height: 56,
        color:  const Color(0xFFFF6933).withValues(alpha: 0.1),
        child:  const Icon(Icons.restaurant,
            color: Color(0xFFFF6933), size: 28),
      );

  Color _colorEstado(String e) {
    switch (e) {
      case 'pendiente':  return Colors.orange;
      case 'aprobado':   return Colors.green;
      case 'rechazado':  return Colors.red;
      default:           return Colors.grey;
    }
  }

  String _etiquetaEstado(String e) {
    switch (e) {
      case 'pendiente':  return 'Pendiente';
      case 'aprobado':   return 'Aprobado';
      case 'rechazado':  return 'Rechazado';
      default:           return e;
    }
  }
}

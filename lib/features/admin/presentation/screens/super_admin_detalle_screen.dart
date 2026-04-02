import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/super_admin_provider.dart';

/// Pantalla de detalle de un restaurante en el panel super admin.
/// Permite ver info y aprobar o rechazar.
class SuperAdminDetalleScreen extends ConsumerStatefulWidget {
  final String restauranteId;
  const SuperAdminDetalleScreen({super.key, required this.restauranteId});

  @override
  ConsumerState<SuperAdminDetalleScreen> createState() =>
      _SuperAdminDetalleScreenState();
}

class _SuperAdminDetalleScreenState
    extends ConsumerState<SuperAdminDetalleScreen> {
  bool _cargando = false;

  Future<void> _aprobar(RestauranteResumen rest) async {
    setState(() => _cargando = true);
    try {
      await aprobarRestaurante(
          Supabase.instance.client, widget.restauranteId);
      ref.invalidate(superAdminRestaurantesProvider);
      if (mounted) {
        _mostrarSnack('✅ ${rest.nombre} aprobado', Colors.green);
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/super-admin');
        }
      }
    } catch (e) {
      if (mounted) _mostrarSnack('Error: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _aprobarPromo(RestauranteResumen rest) async {
    setState(() => _cargando = true);
    try {
      await aprobarConPromocion(
          Supabase.instance.client, widget.restauranteId);
      ref.invalidate(superAdminRestaurantesProvider);
      if (mounted) {
        _mostrarSnack('🎁 ${rest.nombre} aprobado con promoción (30 días)', Colors.orange);
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/super-admin');
        }
      }
    } catch (e) {
      if (mounted) _mostrarSnack('Error: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _confirmarRechazo(RestauranteResumen rest) async {
    final motivoCtrl = TextEditingController();
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar solicitud'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Por qué se rechaza a ${rest.nombre}?'),
            const SizedBox(height: 12),
            TextField(
              controller:  motivoCtrl,
              maxLines:    3,
              decoration: const InputDecoration(
                hintText:  'Ej: Documentación incompleta...',
                border:    OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rechazar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmado != true) return;
    if (motivoCtrl.text.trim().isEmpty) {
      _mostrarSnack('Ingresá un motivo de rechazo', Colors.orange);
      return;
    }

    setState(() => _cargando = true);
    try {
      await rechazarRestaurante(
          Supabase.instance.client,
          widget.restauranteId,
          motivoCtrl.text.trim());
      ref.invalidate(superAdminRestaurantesProvider);
      if (mounted) {
        _mostrarSnack('❌ ${rest.nombre} rechazado', Colors.red);
        context.pop();
      }
    } catch (e) {
      if (mounted) _mostrarSnack('Error: $e', Colors.red);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:         Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior:        SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Buscamos el restaurante buscando en cualquiera de los tres estados
    final asyncPendientes = ref.watch(
        superAdminRestaurantesProvider('pendiente'));
    final asyncAprobados  = ref.watch(
        superAdminRestaurantesProvider('aprobado'));
    final asyncRechazados = ref.watch(
        superAdminRestaurantesProvider('rechazado'));

    RestauranteResumen? rest;
    for (final async in [asyncPendientes, asyncAprobados, asyncRechazados]) {
      async.whenData((lista) {
        final found = lista.where((r) => r.id == widget.restauranteId);
        if (found.isNotEmpty) rest = found.first;
      });
    }

    if (rest == null) {
      return const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: Color(0xFFFF6933))),
      );
    }

    final r = rest!;
    final color = _colorEstado(r.estado);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(r.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            if (r.imagenUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  r.imagenUrl!,
                  width:  double.infinity,
                  height: 200,
                  fit:    BoxFit.cover,
                  errorBuilder: (_, _, _) => _imgPlaceholder(),
                ),
              )
            else
              _imgPlaceholder(),

            const SizedBox(height: 20),

            // Datos
            _InfoCard(
              items: [
                _InfoRow('Nombre',    r.nombre),
                _InfoRow('Categoría', r.categoria ?? '-'),
                _InfoRow('Estado',    r.estado),
                if (r.motivoRechazo != null)
                  _InfoRow('Motivo rechazo', r.motivoRechazo!),
              ],
            ),

            const SizedBox(height: 24),

            // Estado badge grande
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color:        color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_iconEstado(r.estado), color: color, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _etiquetaEstado(r.estado),
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Acciones (solo si no está ya aprobado)
            if (!_cargando) ...[
              if (r.estado != 'aprobado')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Aprobar restaurante'),
                    onPressed: () => _aprobar(r),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

              if (r.estado == 'pendiente') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.card_giftcard),
                    label: const Text('Aprobar con promoción (Gratis)'),
                    onPressed: () => _aprobarPromo(r),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],

              if (r.estado != 'rechazado') ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Rechazar'),
                    onPressed: () => _confirmarRechazo(r),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side:            const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ] else
              const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFFF6933)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
        width:  double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color:        const Color(0xFFFF6933).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.restaurant,
            size: 56, color: Color(0xFFFF6933)),
      );

  Color    _colorEstado(String e)   => e == 'aprobado' ? Colors.green
                                      : e == 'pendiente' ? Colors.orange
                                      : Colors.red;
  IconData _iconEstado(String e)    => e == 'aprobado' ? Icons.check_circle
                                      : e == 'pendiente' ? Icons.hourglass_top
                                      : Icons.cancel;
  String   _etiquetaEstado(String e) => e == 'aprobado' ? 'Aprobado'
                                       : e == 'pendiente' ? 'Pendiente'
                                       : 'Rechazado';
}

// ── Widgets auxiliares ─────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final List<_InfoRow> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          item.label,
                          style: const TextStyle(
                              color:      Colors.grey,
                              fontSize:   13,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.value,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _InfoRow {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);
}

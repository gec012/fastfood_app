import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/perfil_provider.dart';
import '../../domain/entities/direccion.dart';

class DireccionesScreen extends ConsumerWidget {
  const DireccionesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Mis direcciones'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _DireccionesList(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _mostrarFormDireccion(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Agregar nueva dirección'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarFormDireccion(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FormDireccion(onGuardar: (datos) async {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) return;

        await ref.read(direccionRepositoryProvider).agregarDireccion(
          userId: userId,
          calle: datos['calle'],
          numero: datos['numero'],
          ciudad: datos['ciudad'],
        );

        ref.invalidate(direccionesProvider);
        if (ctx.mounted) Navigator.pop(ctx);
      }),
    );
  }
}

class _DireccionesList extends ConsumerWidget {
  const _DireccionesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDirecciones = ref.watch(direccionesProvider);

    return asyncDirecciones.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6933)),
      ),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (direcciones) {
        if (direcciones.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(40),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.location_off_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No tenés direcciones guardadas',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: direcciones.map((dir) => _DireccionCard(
            direccion: dir,
            onEliminar: () async {
              try {
                await ref.read(direccionRepositoryProvider).eliminarDireccion(dir.id);
                ref.invalidate(direccionesProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dirección eliminada')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al eliminar: $e')),
                  );
                }
              }
            },
            onMarcarPrincipal: () async {
              try {
                final userId = Supabase.instance.client.auth.currentUser?.id;
                if (userId == null) return;
                await ref.read(direccionRepositoryProvider)
                    .marcarPrincipal(dir.id, userId);
                ref.invalidate(direccionesProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dirección principal actualizada')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
          )).toList(),
        );
      },
    );
  }
}

class _DireccionCard extends StatelessWidget {
  final Direccion direccion;
  final VoidCallback onEliminar;
  final VoidCallback onMarcarPrincipal;

  const _DireccionCard({
    required this.direccion,
    required this.onEliminar,
    required this.onMarcarPrincipal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: direccion.esPrincipal
              ? const Color(0xFFFF6933)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6933).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: Color(0xFFFF6933),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  direccion.direccionCompleta,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                if (direccion.esPrincipal)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6933).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PRINCIPAL',
                      style: TextStyle(
                        color: Color(0xFFFF6933),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.grey),
            itemBuilder: (ctx) => [
              if (!direccion.esPrincipal)
                PopupMenuItem(
                  onTap: onMarcarPrincipal,
                  child: const Row(
                    children: [
                      Icon(Icons.star_outline, size: 18),
                      SizedBox(width: 8),
                      Text('Marcar como principal'),
                    ],
                  ),
                ),
              PopupMenuItem(
                onTap: onEliminar,
                child: const Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Eliminar', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormDireccion extends StatefulWidget {
  final Function(Map<String, dynamic>) onGuardar;
  const _FormDireccion({required this.onGuardar});

  @override
  State<_FormDireccion> createState() => _FormDireccionState();
}

class _FormDireccionState extends State<_FormDireccion> {
  final _formKey = GlobalKey<FormState>();
  final _calleCtrl = TextEditingController();
  final _numeroCtrl = TextEditingController();
  final _ciudadCtrl = TextEditingController();
  bool _cargando = false;

  @override
  void dispose() {
    _calleCtrl.dispose();
    _numeroCtrl.dispose();
    _ciudadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24, right: 24, top: 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nueva dirección',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _calleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Calle',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _numeroCtrl,
                      decoration: const InputDecoration(labelText: 'Número'),
                      validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _ciudadCtrl,
                      decoration: const InputDecoration(labelText: 'Ciudad'),
                      validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _cargando ? null : () async {
                    if (!_formKey.currentState!.validate()) return;
                    setState(() => _cargando = true);
                    await widget.onGuardar({
                      'calle': _calleCtrl.text.trim(),
                      'numero': _numeroCtrl.text.trim(),
                      'ciudad': _ciudadCtrl.text.trim(),
                    });
                    if (mounted) setState(() => _cargando = false);
                  },
                  child: _cargando
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Guardar dirección', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

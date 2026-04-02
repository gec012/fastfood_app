import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/admin_provider.dart';

class AdminPromotionsScreen extends ConsumerStatefulWidget {
  const AdminPromotionsScreen({super.key});

  @override
  ConsumerState<AdminPromotionsScreen> createState() => _AdminPromotionsScreenState();
}

class _AdminPromotionsScreenState extends ConsumerState<AdminPromotionsScreen> {
  
  Future<void> _editarOferta(Map<String, dynamic> producto) async {
    final TextEditingController controller = TextEditingController(
      text: producto['precio_oferta']?.toString() ?? ''
    );

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Oferta: ${producto['nombre']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Precio original: \$${producto['precio']}'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Precio de oferta',
                hintText: 'Ej: 9.99',
                prefixIcon: Icon(Icons.sell_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Dejá en blanco para eliminar la oferta.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6933)),
            child: const Text('Guardar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final double? nuevoPrecio = double.tryParse(controller.text);
      try {
        await updatePrecioOferta(Supabase.instance.client, producto['id'], nuevoPrecio);
        ref.invalidate(adminProductosProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Oferta actualizada')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncProductos = ref.watch(adminProductosProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Promociones y Ofertas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: asyncProductos.when(
        data: (productos) {
          if (productos.isEmpty) {
            return const Center(child: Text('No tenés productos cargados.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final p = productos[index];
              final hasOffer = p['precio_oferta'] != null;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(p['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Precio base: \$${p['precio']}'),
                      if (hasOffer)
                        Text(
                          'Oferta actual: \$${p['precio_oferta']}',
                          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => _editarOferta(p),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasOffer ? Colors.orange.withValues(alpha: 0.1) : const Color(0xFFFF6933),
                      foregroundColor: hasOffer ? Colors.orange : Colors.white,
                      elevation: 0,
                    ),
                    child: Text(hasOffer ? 'Editar' : 'Activar'),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFFF6933))),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

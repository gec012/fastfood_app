import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/carrito_provider.dart';
import '../../domain/entities/carrito_item.dart';

class CarritoScreen extends ConsumerWidget {
  const CarritoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carrito = ref.watch(carritoProvider);

    // Si el carrito está vacío, mostramos un estado vacío con un botón para volver.
    // Esto es más estable que una redirección asíncrona en el build.
    if (carrito.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Carrito')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('Tu carrito está vacío', style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const FittedBox(
                  child: Text('Ir a comprar'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Mi Carrito'),
        backgroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: () => ref.read(carritoProvider.notifier).vaciar(),
            child: const Text('Vaciar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Nombre del restaurante
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color:   Colors.white,
            child: Row(
              children: [
                const Icon(Icons.restaurant, color: Color(0xFFFF6933), size: 18),
                const SizedBox(width: 8),
                Text(
                  carrito.items.first.restauranteNombre,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Lista de items
          Expanded(
            child: ListView.builder(
              padding:   const EdgeInsets.all(16),
              itemCount: carrito.items.length,
              itemBuilder: (context, index) {
                final item = carrito.items[index];
                return Container(
                  margin:  const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:        Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // Imagen
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 70, height: 70,
                          child: item.imagenUrl != null
                              ? Image.network(item.imagenUrl!, fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _placeholder())
                              : _placeholder(),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nombre,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${item.precio.toStringAsFixed(0)}',
                              style: const TextStyle(color: Color(0xFFFF6933)),
                            ),
                          ],
                        ),
                      ),

                      // Controles cantidad
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => ref
                                .read(carritoProvider.notifier)
                                .quitar(item.productoId),
                            child: Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFFF6933)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.remove, size: 14,
                                  color: Color(0xFFFF6933)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '${item.cantidad}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref
                                .read(carritoProvider.notifier)
                                .agregar(CarritoItem(
                                  productoId:        item.productoId,
                                  nombre:            item.nombre,
                                  precio:            item.precio,
                                  costoEnvio:        item.costoEnvio,
                                  imagenUrl:         item.imagenUrl,
                                  restauranteId:     item.restauranteId,
                                  restauranteNombre: item.restauranteNombre,
                                )),
                            child: Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(
                                color:        const Color(0xFFFF6933),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(Icons.add, size: 14,
                                  color: Colors.white),
                            ),
                          ),
                        ],
                      ),

                      // Subtotal
                      const SizedBox(width: 12),
                      Text(
                        '\$${item.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Resumen
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal',
                        style: TextStyle(color: Colors.grey)),
                    Text('\$${carrito.subtotal.toStringAsFixed(0)}'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Envío',
                        style: TextStyle(color: Colors.grey)),
                    Text('\$${carrito.costoEnvio.toStringAsFixed(0)}'),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      '\$${carrito.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize:   20,
                        fontWeight: FontWeight.bold,
                        color:      Color(0xFFFF6933),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _confirmarPedido(context),
                    child: const Text('Confirmar pedido'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmarPedido(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;

    if (session == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Iniciá sesión', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'Para confirmar tu pedido necesitás iniciar sesión o crear una cuenta.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancelar', style: TextStyle(color: Colors.grey.shade600)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/login');
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const FittedBox(
                child: Text('Iniciar sesión'),
              ),
            ),
          ],
        ),
      );
    } else {
      // Logueado → va al checkout
      context.push('/checkout');
    }
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFFF6933).withValues(alpha: 0.1),
      child: const Icon(Icons.fastfood, color: Color(0xFFFF6933)),
    );
  }
}
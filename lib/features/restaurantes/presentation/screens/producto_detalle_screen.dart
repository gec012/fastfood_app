import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/producto.dart';
import '../../domain/entities/restaurante.dart';
import '../../../carrito/presentation/providers/carrito_provider.dart';
import '../../../carrito/domain/entities/carrito_item.dart';

/// Pantalla de detalle de producto
/// Permite ver la foto en grande, descripción y seleccionar la cantidad a agregar
class ProductoDetalleScreen extends ConsumerStatefulWidget {
  final Producto producto;
  final Restaurante restaurante;

  const ProductoDetalleScreen({
    super.key,
    required this.producto,
    required this.restaurante,
  });

  @override
  ConsumerState<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends ConsumerState<ProductoDetalleScreen> {
  int _cantidad = 1;

  void _incrementar() => setState(() => _cantidad++);
  void _decrementar() {
    if (_cantidad > 1) setState(() => _cantidad--);
  }

  void _agregarAlCarrito() {
    for (int i = 0; i < _cantidad; i++) {
        ref.read(carritoProvider.notifier).agregar(
          CarritoItem(
            productoId: widget.producto.id,
            nombre: widget.producto.nombre,
            precio: widget.producto.precio,
            costoEnvio: widget.restaurante.costoEnvio,
            imagenUrl: widget.producto.imagenUrl,
            restauranteId: widget.restaurante.id,
            restauranteNombre: widget.restaurante.nombre,
          ),
        );
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.black, size: 20),
              ),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: widget.producto.imagenUrl != null
                  ? CachedNetworkImage(
                      imageUrl: widget.producto.imagenUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[100],
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                     widget.producto.nombre,
                     style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                   ),
                   const SizedBox(height: 12),
                   Text(
                     '\$${widget.producto.precio.toStringAsFixed(0)}',
                     style: const TextStyle(
                       fontSize: 24,
                       fontWeight: FontWeight.bold,
                       color: Color(0xFFFF6933),
                     ),
                   ),
                   const SizedBox(height: 24),
                   if (widget.producto.descripcion != null && widget.producto.descripcion!.isNotEmpty) ...[
                     const Text(
                       'Descripción del producto',
                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                     ),
                     const SizedBox(height: 12),
                     Text(
                       widget.producto.descripcion!,
                       style: TextStyle(fontSize: 16, color: Colors.black.withValues(alpha: 0.7), height: 1.6),
                     ),
                   ] else ...[
                     const SizedBox(height: 20),
                     Center(
                       child: Text(
                         'Sin descripción disponible',
                         style: TextStyle(color: Colors.grey.shade400, fontStyle: FontStyle.italic),
                       ),
                     ),
                   ],
                   const SizedBox(height: 120), // espacio para el bottom navbar flotante
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Selector de cantidad
                    Container(
                      height: 48,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, size: 20),
                            onPressed: _decrementar,
                            color: _cantidad > 1 ? Colors.black : Colors.grey,
                          ),
                          Text(
                            '$_cantidad',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, size: 20),
                            onPressed: _incrementar,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Botón Añadir a carrito
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _agregarAlCarrito,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6933),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Agregar - \$${(widget.producto.precio * _cantidad).toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFF6933).withValues(alpha: 0.1),
            const Color(0xFFFF6933).withValues(alpha: 0.02),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fastfood_rounded, size: 80, color: const Color(0xFFFF6933).withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(
              'No hay imagen disponible',
              style: TextStyle(
                color: const Color(0xFFFF6933).withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

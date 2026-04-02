import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/resenas_provider.dart';
import '../providers/restaurante_provider.dart';
import '../../domain/entities/producto.dart';
import '../../domain/entities/restaurante.dart';
import '../../../carrito/presentation/providers/carrito_provider.dart';
import '../../../carrito/domain/entities/carrito_item.dart';

/// Provider de búsqueda dentro del restaurante
final busquedaRestauranteProvider = StateProvider<String>((ref) => '');

/// RestauranteScreen — muestra el menú del restaurante
/// y permite agregar productos al carrito.
class RestauranteScreen extends ConsumerWidget {
  final String restauranteId;
  const RestauranteScreen({super.key, required this.restauranteId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRestaurante = ref.watch(restauranteProvider(restauranteId));
    final asyncProductos   = ref.watch(productosProvider(restauranteId));
    final carrito          = ref.watch(carritoProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      body: asyncRestaurante.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFFF6933))),
        error:   (e, _) => Center(child: Text('Error: $e')),
        data:    (restaurante) => CustomScrollView(
          slivers: [
            // Header con imagen del restaurante
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: Colors.white,
              leading: IconButton(
                icon: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.arrow_back, color: Colors.black),
                ),
                onPressed: () => context.pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: restaurante.imagenUrl != null
                    ? CachedNetworkImage(
                        imageUrl: restaurante.imagenUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => _headerPlaceholder(),
                      )
                    : _headerPlaceholder(),
              ),
            ),

            // Info del restaurante
            SliverToBoxAdapter(
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurante.nombre,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      restaurante.categoria ?? '',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _infoChip(
                          Icons.star,             
                          '${restaurante.rating.toStringAsFixed(1)}${restaurante.cantidadCalificaciones > 0 ? ' (${restaurante.cantidadCalificaciones})' : ''}', 
                          Colors.amber
                        ),
                        const SizedBox(width: 12),
                        _infoChip(Icons.schedule,         restaurante.tiempoEntrega ?? '', Colors.grey),
                        const SizedBox(width: 12),
                        _infoChip(Icons.delivery_dining,
                          restaurante.costoEnvio == 0 ? 'Gratis' : '\$${restaurante.costoEnvio.toStringAsFixed(0)}',
                          Colors.grey),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Buscador interno
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: TextField(
                  onChanged: (valor) => ref
                      .read(busquedaRestauranteProvider.notifier)
                      .state = valor.toLowerCase(),
                  decoration: InputDecoration(
                    hintText:   'Buscar en ${restaurante.nombre}...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled:     true,
                    fillColor:  const Color(0xFFF1F5F9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:   BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),

            // Sección de Reseñas (opcional, solo si hay)
            if (restaurante.cantidadCalificaciones > 0)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: Text(
                        'Opiniones de clientes',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(
                      height: 110,
                      child: ref.watch(resenasRestauranteProvider(restauranteId)).when(
                        data: (resenas) => resenas.isEmpty 
                          ? const SizedBox.shrink()
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              itemCount: resenas.length,
                              itemBuilder: (context, index) {
                                final resena = resenas[index];
                                return Container(
                                  width: 260,
                                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          ...List.generate(5, (i) => Icon(
                                            i < resena.calificacion ? Icons.star : Icons.star_border,
                                            size: 14,
                                            color: Colors.amber,
                                          )),
                                          const Spacer(),
                                          Text(
                                            '${resena.createdAt.day}/${resena.createdAt.month}',
                                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        resena.comentario ?? 'Sin comentarios',
                                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),

            // Lista de productos
            asyncProductos.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator(color: Color(0xFFFF6933))),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error: $e')),
              ),
              data: (productos) {
                final busqueda = ref.watch(busquedaRestauranteProvider);

                // Filtrar por búsqueda
                final filtrados = busqueda.isEmpty
                    ? productos
                    : productos
                        .where((p) =>
                            p.nombre.toLowerCase().contains(busqueda) ||
                            (p.descripcion?.toLowerCase().contains(busqueda) ?? false))
                        .toList();

                if (filtrados.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            const Icon(Icons.search_off,
                                size: 48, color: Colors.grey),
                            const SizedBox(height: 8),
                            Text(
                              'No encontramos "$busqueda"',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                // Agrupamos por categoría
                final categorias = filtrados.map((p) => p.categoria ?? 'Otros').toSet().toList();

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, catIndex) {
                      final categoria = categorias[catIndex];
                      final productosCat = filtrados
                          .where((p) => (p.categoria ?? 'Otros') == categoria)
                          .toList();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                            child: Text(
                              categoria,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ...productosCat.map((producto) => _ProductoCard(
                            producto:   producto,
                            restaurante: restaurante,
                          )),
                        ],
                      );
                    },
                    childCount: categorias.length,
                  ),
                );
              },
            ),

            // Espacio para el botón del carrito
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),

      // Botón flotante del carrito
      floatingActionButton: carrito.cantidadTotal > 0
          ? GestureDetector(
              onTap: () => context.push('/carrito'),
              child: Container(
                width:   MediaQuery.of(context).size.width - 32,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color:        const Color(0xFFFF6933),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color:  const Color(0xFFFF6933).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color:        Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.shopping_bag, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${carrito.cantidadTotal} producto${carrito.cantidadTotal > 1 ? 's' : ''}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      '\$${carrito.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color:      Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize:   18,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _headerPlaceholder() {
    return Container(
      color: const Color(0xFFFF6933).withValues(alpha: 0.1),
      child: const Center(
        child: Icon(Icons.restaurant, size: 64, color: Color(0xFFFF6933)),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

/// Card de producto con botón para agregar al carrito
class _ProductoCard extends ConsumerWidget {
  final Producto    producto;
  final Restaurante restaurante;

  const _ProductoCard({
    required this.producto,
    required this.restaurante,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carrito     = ref.watch(carritoProvider);
    final enCarrito   = carrito.items.where((i) => i.productoId == producto.id).firstOrNull;
    final cantidad    = enCarrito?.cantidad ?? 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset:     const Offset(0, 2),
          ),
        ],
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          context.push('/producto_detalle', extra: {
            'producto': producto,
            'restaurante': restaurante,
          });
        },
        child: Row(
        children: [
          // Info del producto
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                if (producto.descripcion != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    producto.descripcion!,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '\$${producto.precio.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color:      Color(0xFFFF6933),
                    fontWeight: FontWeight.bold,
                    fontSize:   16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Imagen o placeholder
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width:  90,
              height: 90,
              child: producto.imagenUrl != null
                  ? CachedNetworkImage(
                      imageUrl: producto.imagenUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
          ),

          const SizedBox(width: 8),

          // Botones de cantidad
          Column(
            children: [
              if (cantidad > 0) ...[
                GestureDetector(
                  onTap: () => ref.read(carritoProvider.notifier).quitar(producto.id),
                  child: Container(
                    width:  32,
                    height: 32,
                    decoration: BoxDecoration(
                      border:       Border.all(color: const Color(0xFFFF6933)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.remove, color: Color(0xFFFF6933), size: 16),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$cantidad',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
              ],
              GestureDetector(
                onTap: () => ref.read(carritoProvider.notifier).agregar(
                      CarritoItem(
                        productoId:        producto.id,
                        nombre:            producto.nombre,
                        precio:            producto.precio,
                        costoEnvio:        restaurante.costoEnvio,
                        imagenUrl:         producto.imagenUrl,
                        restauranteId:     restaurante.id,
                        restauranteNombre: restaurante.nombre,
                      ),
                    ),
                child: Container(
                  width:  32,
                  height: 32,
                  decoration: BoxDecoration(
                    color:        const Color(0xFFFF6933),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFFFF6933).withValues(alpha: 0.1),
      child: const Icon(Icons.fastfood, color: Color(0xFFFF6933)),
    );
  }
}

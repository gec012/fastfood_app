import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/restaurante_provider.dart';
import '../../domain/entities/restaurante.dart';
import '../../../../core/utils/auth_utils.dart';
import '../../../auth/presentation/providers/perfil_provider.dart';

/// Provider del filtro de categoría seleccionado
final categoriaSeleccionadaProvider = StateProvider<String?>((ref) => null);

/// Provider del texto de búsqueda
final busquedaProvider = StateProvider<String>((ref) => '');

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busqueda              = ref.watch(busquedaProvider);
    final asyncRestaurantes     = ref.watch(restaurantesBusquedaProvider(busqueda));
    final categoriaSeleccionada = ref.watch(categoriaSeleccionadaProvider);
    final usuario = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: InkWell(
          onTap: () => _mostrarSelectorDireccion(context, ref),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                usuario != null
                    ? '¡Hola, ${usuario.userMetadata?['nombre'] ?? 'Usuario'}!'
                    : '¡Hola!',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Color(0xFFFF6933), size: 16),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Consumer(
                      builder: (context, ref, child) {
                        final asyncDirs = ref.watch(direccionesProvider);
                        return asyncDirs.when(
                          data: (dirs) {
                            if (dirs.isEmpty) return const Text('Sin dirección', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold));
                            final principal = dirs.firstWhere((d) => d.esPrincipal, orElse: () => dirs.first);
                            return Text(
                              principal.direccionCompleta,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            );
                          },
                          loading: () => const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2)),
                          error: (_, _) => const Text('Error', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 16),
                ],
              ),
            ],
          ),
        ),
        actions: [
          FutureBuilder<bool>(
            future: esSuperAdmin(),
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return IconButton(
                  icon:     const Icon(Icons.verified_user_outlined),
                  tooltip:  'Panel Super Admin',
                  onPressed: () => context.push('/super-admin'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          FutureBuilder<bool>(
            future: esAdmin(),
            builder: (context, snapshot) {
              if (snapshot.data == true) {
                return IconButton(
                  icon:     const Icon(Icons.admin_panel_settings_outlined),
                  onPressed: () => context.push('/admin'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const CircleAvatar(
              backgroundColor: Color(0xFFFF6933),
              radius: 16,
              child: Icon(Icons.person, color: Colors.white, size: 18),
            ),
            onPressed: () => context.go('/perfil'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Barra de búsqueda
          Container(
            color:   Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (valor) => ref
                        .read(busquedaProvider.notifier)
                        .state = valor.toLowerCase(),
                    decoration: InputDecoration(
                      hintText:    'Buscar hamburguesas, pizza...',
                      prefixIcon:  const Icon(Icons.search, color: Colors.grey),
                      filled:      true,
                      fillColor:   const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:   BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width:  44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:        const Color(0xFFFF6933),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),

          // Categorías
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              children: [
                _CategoriaItem(
                  icon:       Icons.apps,
                  label:      'Todos',
                  seleccionado: categoriaSeleccionada == null,
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = null,
                ),
                _CategoriaItem(
                  icon:       Icons.local_pizza,
                  label:      'Pizza',
                  seleccionado: categoriaSeleccionada == 'Pizzas',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Pizzas',
                ),
                _CategoriaItem(
                  icon:       Icons.lunch_dining,
                  label:      'Burger',
                  seleccionado: categoriaSeleccionada == 'Burgers',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Burgers',
                ),
                _CategoriaItem(
                  icon:       Icons.set_meal,
                  label:      'Sushi',
                  seleccionado: categoriaSeleccionada == 'Sushi',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Sushi',
                ),
                _CategoriaItem(
                  icon:       Icons.bakery_dining,
                  label:      'Empanadas',
                  seleccionado: categoriaSeleccionada == 'Empanadas',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Empanadas',
                ),
                _CategoriaItem(
                  icon:       Icons.ramen_dining,
                  label:      'Pastas',
                  seleccionado: categoriaSeleccionada == 'Pastas',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Pastas',
                ),
                _CategoriaItem(
                  icon:       Icons.icecream,
                  label:      'Postres',
                  seleccionado: categoriaSeleccionada == 'Postres',
                  onTap: () => ref
                      .read(categoriaSeleccionadaProvider.notifier)
                      .state = 'Postres',
                ),
              ],
            ),
          ),

          // Título
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              busqueda.isNotEmpty
                  ? 'Resultados para "$busqueda"'
                  : (categoriaSeleccionada ?? 'Restaurantes destacados'),
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),

          // Lista de restaurantes
          Expanded(
            child: asyncRestaurantes.when(
              loading: () => const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFFF6933)),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (restaurantes) {

                // Filtrar por categoría seleccionada
                final filtrados = categoriaSeleccionada == null
                    ? restaurantes
                    : restaurantes
                        .where((r) => r.categoria == categoriaSeleccionada)
                        .toList();

                if (filtrados.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          busqueda.isNotEmpty
                              ? 'No encontramos "$busqueda"'
                              : 'No hay restaurantes de $categoriaSeleccionada',
                          style: const TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () {
                            ref.read(busquedaProvider.notifier).state = '';
                            ref.read(categoriaSeleccionadaProvider.notifier).state = null;
                          },
                          child: const Text('Limpiar filtros'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding:   const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtrados.length,
                  itemBuilder: (context, index) {
                    return _RestauranteCard(
                        restaurante: filtrados[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarSelectorDireccion(BuildContext context, WidgetRef ref) {
    if (!estaLogueado) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Iniciá sesión', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text(
            'Para agregar o gestionar direcciones, necesitás iniciar sesión o crear una cuenta.',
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
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                '¿Dónde recibís tu comida?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Consumer(
              builder: (ctx, ref, child) {
                final asyncDirs = ref.watch(direccionesProvider);
                return asyncDirs.when(
                  data: (dirs) {
                    if (dirs.isEmpty) {
                      return ListTile(
                        leading: const Icon(Icons.add_location_alt, color: Color(0xFFFF6933)),
                        title: const Text('Agregar nueva dirección'),
                        onTap: () {
                          Navigator.pop(ctx);
                          context.push('/perfil/direcciones');
                        },
                      );
                    }
                    return Column(
                      children: [
                        ...dirs.map((dir) => ListTile(
                          leading: Icon(
                            dir.esPrincipal ? Icons.location_on : Icons.location_on_outlined,
                            color: const Color(0xFFFF6933),
                          ),
                          title: Text(dir.direccionCompleta),
                          trailing: dir.esPrincipal 
                            ? const Icon(Icons.check, color: Colors.green, size: 18)
                            : null,
                          onTap: () async {
                            final userId = Supabase.instance.client.auth.currentUser?.id;
                            if (userId != null) {
                              await ref.read(direccionRepositoryProvider).marcarPrincipal(dir.id, userId);
                              ref.invalidate(direccionesProvider);
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        )),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.settings_outlined),
                          title: const Text('Gestionar direcciones'),
                          onTap: () {
                            Navigator.pop(ctx);
                            context.push('/perfil/direcciones');
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Error: $e')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Item de categoría con estado seleccionado
class _CategoriaItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final bool     seleccionado;
  final VoidCallback onTap;

  const _CategoriaItem({
    required this.icon,
    required this.label,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width:  60,
              height: 60,
              decoration: BoxDecoration(
                color: seleccionado
                    ? const Color(0xFFFF6933)
                    : const Color(0xFFFF6933).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: seleccionado ? Colors.white : const Color(0xFFFF6933),
                size: 28,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize:   11,
                fontWeight: FontWeight.w600,
                color: seleccionado
                    ? const Color(0xFFFF6933)
                    : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card de restaurante
class _RestauranteCard extends StatelessWidget {
  final Restaurante restaurante;
  const _RestauranteCard({required this.restaurante});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/restaurante/${restaurante.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color:        Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:      Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset:     const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16)),
                  child: restaurante.imagenUrl != null
                      ? CachedNetworkImage(
                          imageUrl: restaurante.imagenUrl!,
                          height: 160,
                          width:  double.infinity,
                          fit:    BoxFit.cover,
                          placeholder: (context, url) => Container(
                            height: 160,
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (_, _, _) =>
                              _imagenPlaceholder(),
                        )
                      : _imagenPlaceholder(),
                ),
                // Badge rating
                Positioned(
                  top:   12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color:        Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color:      Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          restaurante.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize:   12),
                        ),
                        if (restaurante.cantidadCalificaciones > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              '(${restaurante.cantidadCalificaciones})',
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Badge envío gratis
                if (restaurante.costoEnvio == 0)
                  Positioned(
                    bottom: 12,
                    left:   12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:        const Color(0xFFFF6933),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Envío gratis',
                        style: TextStyle(
                            color:      Colors.white,
                            fontSize:   11,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurante.nombre,
                    style: const TextStyle(
                        fontSize:   18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurante.categoria ?? '',
                    style: const TextStyle(
                        color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.schedule,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        restaurante.tiempoEntrega ?? '',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.delivery_dining,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        restaurante.costoEnvio == 0
                            ? 'Envío gratis'
                            : '\$${restaurante.costoEnvio.toStringAsFixed(0)} envío',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagenPlaceholder() {
    return Container(
      height: 160,
      width:  double.infinity,
      color:  const Color(0xFFFF6933).withValues(alpha: 0.1),
      child: const Icon(Icons.restaurant,
          size: 48, color: Color(0xFFFF6933)),
    );
  }
}
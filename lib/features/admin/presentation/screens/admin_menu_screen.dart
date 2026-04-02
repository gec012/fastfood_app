import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/image_picker_widget.dart';
import '../providers/menu_provider.dart';
import '../../../restaurantes/domain/entities/producto.dart';

class AdminMenuScreen extends ConsumerWidget {
  const AdminMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProductos = ref.watch(menuAdminProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F5),
      appBar: AppBar(
        title: const Text('Gestión del menú'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(menuAdminProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF6933),
        onPressed: () => _mostrarFormulario(context, ref, null),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: asyncProductos.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6933)),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (productos) {
          if (productos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.restaurant_menu_outlined,
                      size: 80, color: Colors.grey.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  const Text('No hay productos todavía',
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _mostrarFormulario(context, ref, null),
                    icon:  const Icon(Icons.add),
                    label: const Text('Agregar producto'),
                  ),
                ],
              ),
            );
          }

          // Agrupar por categoría
          final categorias = productos
              .map((p) => p.categoria ?? 'Sin categoría')
              .toSet()
              .toList();

          return ListView.builder(
            padding:   const EdgeInsets.all(16),
            itemCount: categorias.length,
            itemBuilder: (context, catIndex) {
              final categoria = categorias[catIndex];
              final productosCat = productos
                  .where((p) => (p.categoria ?? 'Sin categoría') == categoria)
                  .toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      categoria.toUpperCase(),
                      style: const TextStyle(
                          fontSize:   13,
                          letterSpacing: 1.2,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...productosCat.map((producto) => _ProductoAdminCard(
                    producto:  producto,
                    onEditar:  () => _mostrarFormulario(context, ref, producto),
                    onEliminar: () => _confirmarEliminar(context, ref, producto),
                    onToggle:  (valor) async {
                      await ref
                          .read(adminRepositoryProvider)
                          .toggleDisponible(producto.id, valor);
                      ref.invalidate(menuAdminProvider);
                    },
                  )),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Formulario para crear o editar producto
  void _mostrarFormulario(
      BuildContext context, WidgetRef ref, Producto? producto) {
    final nombreCtrl      = TextEditingController(text: producto?.nombre);
    final descripcionCtrl = TextEditingController(text: producto?.descripcion);
    final precioCtrl      = TextEditingController(text: producto?.precio.toString() ?? '');
    final categoriaCtrl   = TextEditingController(text: producto?.categoria);
    final formKey         = GlobalKey<FormState>();
    String? imagenUrl     = producto?.imagenUrl;
    bool    guardando    = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left:   24,
            right:  24,
            top:    24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    producto == null ? 'Nuevo producto' : 'Editar producto',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Selector de imagen
                  Center(
                    child: ImagePickerWidget(
                      imagenActual: imagenUrl,
                      carpeta:      'productos',
                      size:         140,
                      onImagenSubida: (url) {
                        setModalState(() => imagenUrl = url);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Obligatorio' : null,
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: descripcionCtrl,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller:  precioCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Precio'),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Obligatorio';
                            if (double.tryParse(v) == null) return 'Número inválido';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: categoriaCtrl.text.isEmpty ? null : categoriaCtrl.text,
                          decoration: const InputDecoration(labelText: 'Categoría'),
                          items: [
                            'Pizzas',
                            'Burgers',
                            'Sushi',
                            'Empanadas',
                            'Pastas',
                            'Ensaladas',
                            'Postres',
                            'Bebidas',
                            'Entradas',
                            'Otros',
                          ].map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          )).toList(),
                          onChanged: (valor) {
                            if (valor != null) categoriaCtrl.text = valor;
                          },
                          validator: (v) => v == null || v.isEmpty ? 'Elegí una categoría' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        
                        try {
                          setModalState(() => guardando = true);
                          final asyncId = await ref.read(restauranteIdProvider.future);
                          if (asyncId.isEmpty) throw 'No se encontró un restaurante activo';

                          final datos = {
                            'nombre':         nombreCtrl.text.trim(),
                            'descripcion':    descripcionCtrl.text.trim(),
                            'precio':         double.parse(precioCtrl.text.trim()),
                            'categoria':      categoriaCtrl.text.trim(),
                            'restaurante_id': asyncId,
                            'imagen_url':     imagenUrl,
                          };

                          if (producto == null) {
                            await ref.read(adminRepositoryProvider).crearProducto(datos);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto creado exitosamente')));
                            }
                          } else {
                            await ref.read(adminRepositoryProvider).editarProducto(producto.id, datos);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto actualizado')));
                            }
                          }

                          ref.invalidate(menuAdminProvider);
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                          }
                        } finally {
                          if (ctx.mounted) setModalState(() => guardando = false);
                        }
                      },
                      child: guardando 
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(producto == null ? 'Crear' : 'Guardar cambios'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Confirmar eliminación de producto
  void _confirmarEliminar(
      BuildContext context, WidgetRef ref, Producto producto) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar "${producto.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(adminRepositoryProvider)
                  .eliminarProducto(producto.id);
              ref.invalidate(menuAdminProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

/// Card de producto en el panel admin
class _ProductoAdminCard extends StatelessWidget {
  final Producto   producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final Function(bool) onToggle;

  const _ProductoAdminCard({
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: producto.disponible
              ? Colors.transparent
              : Colors.red.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: producto.disponible ? Colors.black : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${producto.precio.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color:      Color(0xFFFF6933),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Toggle disponible
          Switch(
            value:     producto.disponible,
            onChanged: onToggle,
            activeThumbColor: const Color(0xFFFF6933),
          ),

          // Menú opciones
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.grey),
            itemBuilder: (ctx) => [
              PopupMenuItem(
                onTap: onEditar,
                child: const Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Editar'),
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

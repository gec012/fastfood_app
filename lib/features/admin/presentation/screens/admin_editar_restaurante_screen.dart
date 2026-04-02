import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/supabase_provider.dart';
import '../../../../core/widgets/image_picker_widget.dart';
import '../providers/admin_provider.dart';

class AdminEditarRestauranteScreen extends ConsumerStatefulWidget {
  const AdminEditarRestauranteScreen({super.key});

  @override
  ConsumerState<AdminEditarRestauranteScreen> createState() =>
      _AdminEditarRestauranteScreenState();
}

class _AdminEditarRestauranteScreenState
    extends ConsumerState<AdminEditarRestauranteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _tiempoEntregaCtrl = TextEditingController();
  final _costoEnvioCtrl = TextEditingController();

  String? _imagenUrl;
  String _categoriaSeleccionada = 'Pizzas';
  bool _cargando = false;
  bool _inicializado = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _tiempoEntregaCtrl.dispose();
    _costoEnvioCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    if (_inicializado) return;
    _inicializado = true;

    final restauranteId = await ref.read(miRestauranteIdProvider.future);
    if (restauranteId.isEmpty) return;

    final data = await ref
        .read(supabaseProvider)
        .from('restaurantes')
        .select()
        .eq('id', restauranteId)
        .single();

    setState(() {
      _nombreCtrl.text = data['nombre'] ?? '';
      _descripcionCtrl.text = data['descripcion'] ?? '';
      _tiempoEntregaCtrl.text = data['tiempo_entrega'] ?? '';
      _costoEnvioCtrl.text = data['costo_envio']?.toString() ?? '0';
      _imagenUrl = data['imagen_url'];
      _categoriaSeleccionada = data['categoria'] ?? 'Pizzas';
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _cargando = true);

    try {
      final restauranteId = await ref.read(miRestauranteIdProvider.future);

      await ref
          .read(supabaseProvider)
          .from('restaurantes')
          .update({
            'nombre': _nombreCtrl.text.trim(),
            'descripcion': _descripcionCtrl.text.trim(),
            'categoria': _categoriaSeleccionada,
            'tiempo_entrega': _tiempoEntregaCtrl.text.trim(),
            'costo_envio': double.tryParse(_costoEnvioCtrl.text) ?? 0,
            if (_imagenUrl != null) 'imagen_url': _imagenUrl,
          })
          .eq('id', restauranteId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Restaurante actualizado'),
            backgroundColor: Color(0xFFFF6933),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _cargarDatos(),
      builder: (context, _) => Scaffold(
        backgroundColor: const Color(0xFFF8F6F5),
        appBar: AppBar(
          title: const Text('Editar restaurante'),
          backgroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagen de portada
                Center(
                  child: Column(
                    children: [
                      const Text(
                        'Foto de portada',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      ImagePickerWidget(
                        imagenActual: _imagenUrl,
                        carpeta: 'restaurantes',
                        size: 180,
                        onImagenSubida: (url) =>
                            setState(() => _imagenUrl = url),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _descripcionCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _categoriaSeleccionada,
                  decoration: const InputDecoration(labelText: 'Categoría'),
                  items:
                      [
                            'Pizzas',
                            'Burgers',
                            'Sushi',
                            'Empanadas',
                            'Pastas',
                            'Ensaladas',
                            'Postres',
                            'Cafetería',
                            'Comida rápida',
                            'Otros',
                          ]
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _categoriaSeleccionada = v);
                    }
                  },
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _tiempoEntregaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tiempo entrega',
                          hintText: '20-30 min',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Obligatorio' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _costoEnvioCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Costo de envío',
                          hintText: '0 para gratis',
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _guardar,
                    child: _cargando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Guardar cambios'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_providers.dart';
import '../../../../core/widgets/image_picker_widget.dart';

/// RegisterRestauranteScreen — registro exclusivo para restaurantes.
/// Crea el usuario, el perfil con rol 'restaurante' y el restaurante.
class RegisterRestauranteScreen extends ConsumerStatefulWidget {
  const RegisterRestauranteScreen({super.key});

  @override
  ConsumerState<RegisterRestauranteScreen> createState() =>
      _RegisterRestauranteScreenState();
}

class _RegisterRestauranteScreenState
    extends ConsumerState<RegisterRestauranteScreen> {
  final _formKey           = GlobalKey<FormState>();
  final _nombreAdminCtrl   = TextEditingController();
  final _emailCtrl         = TextEditingController();
  final _passwordCtrl      = TextEditingController();
  final _nombreRestCtrl    = TextEditingController();
  final _descripcionCtrl   = TextEditingController();
  final _tiempoEntregaCtrl = TextEditingController();

  String? _imagenRestaurante;
  String _categoriaSeleccionada = 'Pizzas';
  bool   _cargando  = false;
  bool   _verPass   = false;
  String? _error;

  @override
  void dispose() {
    _nombreAdminCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nombreRestCtrl.dispose();
    _descripcionCtrl.dispose();
    _tiempoEntregaCtrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _cargando = true; _error = null; });

    try {
      await ref.read(registerRestauranteUseCaseProvider).call(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        nombreAdmin: _nombreAdminCtrl.text.trim(),
        nombreRestaurante: _nombreRestCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim(),
        categoria: _categoriaSeleccionada,
        tiempoEntrega: _tiempoEntregaCtrl.text.trim(),
        imagenUrl: _imagenRestaurante,
      );

      if (mounted) context.go('/pending');
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Registrar restaurante'),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6933).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.restaurant,
                            color: Color(0xFFFF6933), size: 40),
                      ),
                      const SizedBox(height: 12),
                      const Text('Registrá tu restaurante',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('Empezá a recibir pedidos hoy',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ── Datos del administrador ─────────────────
                _seccionTitulo('Datos del administrador'),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _nombreAdminCtrl,
                  decoration: const InputDecoration(
                    labelText:  'Tu nombre',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller:   _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText:  'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Obligatorio';
                    if (!v.contains('@')) return 'Email inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller:  _passwordCtrl,
                  obscureText: !_verPass,
                  decoration: InputDecoration(
                    labelText:  'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_verPass
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _verPass = !_verPass),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Obligatorio';
                    if (v.length < 6) return 'Mínimo 6 caracteres';
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // ── Datos del restaurante ───────────────────
                _seccionTitulo('Datos del restaurante'),
                const SizedBox(height: 12),

                // Foto de portada del restaurante
                Center(
                  child: Column(
                    children: [
                      const Text('Foto de portada',
                          style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 8),
                      ImagePickerWidget(
                        carpeta:      'restaurantes',
                        size:         160,
                        onImagenSubida: (url) {
                          setState(() => _imagenRestaurante = url);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _nombreRestCtrl,
                  decoration: const InputDecoration(
                    labelText:  'Nombre del restaurante',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Obligatorio' : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _descripcionCtrl,
                  maxLines:   2,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _categoriaSeleccionada,
                        decoration: const InputDecoration(
                            labelText: 'Categoría'),
                        items: [
                          'Pizzas', 'Burgers', 'Sushi', 'Empanadas',
                          'Pastas', 'Ensaladas', 'Postres', 'Cafetería',
                          'Comida rápida', 'Otros',
                        ].map((cat) => DropdownMenuItem(
                          value: cat,
                          child: Text(cat),
                        )).toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _categoriaSeleccionada = v);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _tiempoEntregaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tiempo entrega',
                          hintText:  '20-30 min',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Obligatorio' : null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Error
                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:        Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_error!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _registrar,
                    child: _cargando
                        ? const SizedBox(
                            height: 20, width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Registrar restaurante'),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: GestureDetector(
                    onTap: () => context.go('/login'),
                    child: RichText(
                      text: const TextSpan(
                        text: '¿Ya tenés cuenta? ',
                        style: TextStyle(color: Colors.grey),
                        children: [
                          TextSpan(
                            text: 'Iniciá sesión',
                            style: TextStyle(
                              color:      Color(0xFFFF6933),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _seccionTitulo(String titulo) {
    return Text(
      titulo,
      style: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey),
    );
  }
}

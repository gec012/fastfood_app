import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/resena.dart';
import '../providers/resenas_provider.dart';

class ResenaDialog extends ConsumerStatefulWidget {
  final String pedidoId;
  final String restauranteId;

  const ResenaDialog({
    super.key,
    required this.pedidoId,
    required this.restauranteId,
  });

  @override
  ConsumerState<ResenaDialog> createState() => _ResenaDialogState();

  static void show(BuildContext context, {required String pedidoId, required String restauranteId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: ResenaDialog(pedidoId: pedidoId, restauranteId: restauranteId),
      ),
    );
  }
}

class _ResenaDialogState extends ConsumerState<ResenaDialog> {
  int _calificacion = 5;
  final _comentarioController = TextEditingController();
  bool _isLoading = false;

  Future<void> _enviarResena() async {
    final usuarioId = Supabase.instance.client.auth.currentUser?.id;
    if (usuarioId == null) return;

    setState(() => _isLoading = true);
    
    try {
      final resena = Resena(
        id: '', // Supabase generará el UUID
        pedidoId: widget.pedidoId,
        restauranteId: widget.restauranteId,
        usuarioId: usuarioId,
        calificacion: _calificacion,
        comentario: _comentarioController.text.trim(),
        createdAt: DateTime.now(),
      );

      await ref.read(crearResenaUseCaseProvider).call(resena);
      
      // Invalidate providers so the screen updates
      ref.invalidate(resenasRestauranteProvider(widget.restauranteId));

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Gracias por tu calificación!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar reseña: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '¿Qué te pareció tu pedido?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _calificacion ? Icons.star : Icons.star_border,
                  size: 40,
                  color: Colors.amber,
                ),
                onPressed: () {
                  setState(() => _calificacion = index + 1);
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _comentarioController,
            decoration: InputDecoration(
              hintText: 'Cuéntanos tu experiencia (opcional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFFF6933)),
              ),
            ),
            maxLines: 3,
            maxLength: 300,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _enviarResena,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6933),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Enviar Calificación', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}

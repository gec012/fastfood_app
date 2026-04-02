import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/supabase_provider.dart';

/// Widget reutilizable para seleccionar y subir una imagen.
/// Muestra la imagen actual y permite cambiarla.
class ImagePickerWidget extends ConsumerStatefulWidget {
  final String?  imagenActual;
  final String   carpeta;
  final Function(String url) onImagenSubida;
  final double   size;

  const ImagePickerWidget({
    super.key,
    this.imagenActual,
    required this.carpeta,
    required this.onImagenSubida,
    this.size = 120,
  });

  @override
  ConsumerState<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends ConsumerState<ImagePickerWidget> {
  String? _imagenUrl;
  bool    _subiendo = false;

  @override
  void initState() {
    super.initState();
    _imagenUrl = widget.imagenActual;
  }

  Future<void> _seleccionarImagen() async {
    // Mostrar opciones — galería o cámara
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title:   const Text('Elegir de la galería'),
            onTap:   () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title:   const Text('Tomar foto'),
            onTap:   () => Navigator.pop(ctx, ImageSource.camera),
          ),
        ],
      ),
    );

    if (source == null) return;

    setState(() => _subiendo = true);

    final storage = ref.read(storageServiceProvider);
    try {
      final url = await storage.seleccionarYSubirImagen(
        carpeta: widget.carpeta,
        source:  source,
      );

      if (url != null) {
        setState(() => _imagenUrl = url);
        widget.onImagenSubida(url);
      }
    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al subir imagen: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _subiendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _seleccionarImagen,
      child: Container(
        width:  widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color:        const Color(0xFFFF6933).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFF6933).withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: _subiendo
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF6933),
                  strokeWidth: 2,
                ),
              )
            : _imagenUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      _imagenUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _placeholder(),
                    ),
                  )
                : _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            color: Color(0xFFFF6933), size: 32),
        SizedBox(height: 4),
        Text('Agregar foto',
            style: TextStyle(color: Color(0xFFFF6933), fontSize: 11)),
      ],
    );
  }
}

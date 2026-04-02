import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// StorageService — maneja subida de imágenes a Supabase Storage.
/// Centraliza toda la lógica de imágenes en un solo lugar.
class StorageService {
  final SupabaseClient _supabase;
  final _picker = ImagePicker();

  StorageService(this._supabase);

  /// Abre el selector de imagen y sube al Storage.
  /// Devuelve la URL pública de la imagen o null si el usuario cancela.
  Future<String?> seleccionarYSubirImagen({
    required String carpeta,
    ImageSource source = ImageSource.gallery,
  }) async {
    try {
      // Seleccionar imagen
      final imagen = await _picker.pickImage(
        source:    source,
        maxWidth:  700,
        maxHeight: 700,
        imageQuality: 70,
      );

      if (imagen == null) return null;

      // Leer los bytes
      final bytes    = await imagen.readAsBytes();
      String extension = 'jpg'; // default
      if (imagen.name.contains('.')) {
        extension = imagen.name.split('.').last.toLowerCase();
      } else if (imagen.path.contains('.')) {
        extension = imagen.path.split('.').last.toLowerCase();
      }
      
      final userId   = _supabase.auth.currentUser?.id ?? 'anonimo';

      // Nombre único para evitar colisiones
      final fileName = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';
      final path     = '$carpeta/$fileName';

      // Subir a Supabase Storage
      await _supabase.storage
          .from('imagenes')
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$extension',
              upsert: true,
            ),
          );

      // Devolver URL pública
      final url = _supabase.storage
          .from('imagenes')
          .getPublicUrl(path);

      return url;
    } catch (e) {
      debugPrint('Error subiendo imagen: $e');
      rethrow; // Re-lanzar para que el widget lo capture
    }
  }

  /// Elimina una imagen del Storage por su URL
  Future<void> eliminarImagen(String url) async {
    try {
      // Extraer el path desde la URL
      final uri  = Uri.parse(url);
      final path = uri.pathSegments
          .skipWhile((s) => s != 'imagenes')
          .skip(1)
          .join('/');

      await _supabase.storage.from('imagenes').remove([path]);
    } catch (e) {
      debugPrint('Error eliminando imagen: $e');
    }
  }
}

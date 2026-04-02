class Usuario {
  final String id;
  final String email;
  final String nombre;
  final String rol; // 'cliente', 'restaurante', 'admin'
  final String? telefono;

  Usuario({
    required this.id,
    required this.email,
    required this.nombre,
    required this.rol,
    this.telefono,
  });
}

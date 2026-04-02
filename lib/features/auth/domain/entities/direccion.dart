/// Entidad Direccion — dirección de entrega del usuario.
class Direccion {
  final String id;
  final String userId;
  final String calle;
  final String? numero;
  final String ciudad;
  final String? provincia;
  final bool esPrincipal;

  const Direccion({
    required this.id,
    required this.userId,
    required this.calle,
    this.numero,
    required this.ciudad,
    this.provincia,
    required this.esPrincipal,
  });

  factory Direccion.fromMap(Map<String, dynamic> map) {
    return Direccion(
      id: map['id'],
      userId: map['user_id'],
      calle: map['calle'],
      numero: map['numero'],
      ciudad: map['ciudad'],
      provincia: map['provincia'],
      esPrincipal: map['es_principal'] ?? false,
    );
  }

  String get direccionCompleta =>
      '$calle${numero != null ? ' $numero' : ''}, $ciudad';
}

class Cliente {
  final int id;
  final String nombreCompleto;
  final String direccion;
  final String telefono;
  final String email;
  final bool activo;

  Cliente({
    required this.id,
    required this.nombreCompleto,
    required this.direccion,
    required this.telefono,
    required this.email,
    required this.activo,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nombreCompleto: json['nombre_completo'],
      direccion: json['direccion'],
      telefono: json['telefono'],
      email: json['email'],
      activo: json['activo'],
    );
  }
}
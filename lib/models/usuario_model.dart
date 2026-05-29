class UsuarioModel {
  final String id;
  final String nombre;
  final String email;
  final String telefono;
  final String fotoUrl;
  final bool esAdmin;
  final bool esActivo;
  final DateTime fechaCreacion;
  final String direccion;

  UsuarioModel({
    required this.id,
    this.nombre = '',
    this.email = '',
    this.telefono = '',
    this.fotoUrl = '',
    this.esAdmin = false,
    this.esActivo = true,
    DateTime? fechaCreacion,
    this.direccion = '',
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  factory UsuarioModel.fromMap(Map<String, dynamic> map, String id) {
    return UsuarioModel(
      id: id,
      nombre: (map['nombre'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      telefono: (map['telefono'] ?? '').toString(),
      fotoUrl: (map['fotoUrl'] ?? '').toString(),
      esAdmin: (map['esAdmin'] ?? false) as bool,
      esActivo: (map['esActivo'] ?? true) as bool,
      fechaCreacion: (map['fechaCreacion'] as dynamic)?.toDate(),
      direccion: (map['direccion'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'fotoUrl': fotoUrl,
      'esAdmin': esAdmin,
      'esActivo': esActivo,
      'fechaCreacion': fechaCreacion,
      'direccion': direccion,
    };
  }

  UsuarioModel copyWith({
    String? id,
    String? nombre,
    String? email,
    String? telefono,
    String? fotoUrl,
    bool? esAdmin,
    bool? esActivo,
    DateTime? fechaCreacion,
    String? direccion,
  }) {
    return UsuarioModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      esAdmin: esAdmin ?? this.esAdmin,
      esActivo: esActivo ?? this.esActivo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      direccion: direccion ?? this.direccion,
    );
  }
}

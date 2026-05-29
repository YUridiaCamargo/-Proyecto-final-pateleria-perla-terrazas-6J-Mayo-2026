class CategoriaModel {
  final String id;
  final String nombre;
  final String descripcion;
  final String imagenUrl;
  final bool estaActiva;

  CategoriaModel({
    required this.id,
    this.nombre = '',
    this.descripcion = '',
    this.imagenUrl = '',
    this.estaActiva = true,
  });

  factory CategoriaModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoriaModel(
      id: id,
      nombre: (map['nombre'] ?? '').toString(),
      descripcion: (map['descripcion'] ?? '').toString(),
      imagenUrl: (map['imagenUrl'] ?? '').toString(),
      estaActiva: (map['estaActiva'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'imagenUrl': imagenUrl,
      'estaActiva': estaActiva,
    };
  }

  CategoriaModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? imagenUrl,
    bool? estaActiva,
  }) {
    return CategoriaModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      estaActiva: estaActiva ?? this.estaActiva,
    );
  }
}

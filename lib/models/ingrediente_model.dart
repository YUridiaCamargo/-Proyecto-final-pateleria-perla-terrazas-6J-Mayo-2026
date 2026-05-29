class IngredienteModel {
  final String id;
  final String nombre;
  final String descripcion;
  final bool activo;

  IngredienteModel({
    this.id = '',
    this.nombre = '',
    this.descripcion = '',
    this.activo = true,
  });

  factory IngredienteModel.fromMap(Map<String, dynamic> map) {
    return IngredienteModel(
      id: (map['id'] ?? '').toString(),
      nombre: (map['nombre'] ?? '').toString(),
      descripcion: (map['descripcion'] ?? '').toString(),
      activo: (map['activo'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'activo': activo,
    };
  }

  IngredienteModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    bool? activo,
  }) {
    return IngredienteModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      activo: activo ?? this.activo,
    );
  }
}

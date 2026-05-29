class ProductoModel {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String categoriaId;
  final String categoriaNombre;
  final String imagenUrl;
  final bool estaDisponible;
  final int stock;
  final DateTime fechaCreacion;

  ProductoModel({
    required this.id,
    this.nombre = '',
    this.descripcion = '',
    this.precio = 0.0,
    this.categoriaId = '',
    this.categoriaNombre = '',
    this.imagenUrl = '',
    this.estaDisponible = true,
    this.stock = 0,
    DateTime? fechaCreacion,
  }) : fechaCreacion = fechaCreacion ?? DateTime.now();

  factory ProductoModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductoModel(
      id: id,
      nombre: (map['nombre'] ?? '').toString(),
      descripcion: (map['descripcion'] ?? '').toString(),
      precio: (map['precio'] ?? 0).toDouble(),
      categoriaId: (map['categoriaId'] ?? '').toString(),
      categoriaNombre: (map['categoriaNombre'] ?? '').toString(),
      imagenUrl: (map['imagenUrl'] ?? '').toString(),
      estaDisponible: (map['estaDisponible'] ?? true) as bool,
      stock: (map['stock'] ?? 0).toInt(),
      fechaCreacion: (map['fechaCreacion'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'categoriaId': categoriaId,
      'categoriaNombre': categoriaNombre,
      'imagenUrl': imagenUrl,
      'estaDisponible': estaDisponible,
      'stock': stock,
      'fechaCreacion': fechaCreacion,
    };
  }

  ProductoModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? precio,
    String? categoriaId,
    String? categoriaNombre,
    String? imagenUrl,
    bool? estaDisponible,
    int? stock,
    DateTime? fechaCreacion,
  }) {
    return ProductoModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      categoriaId: categoriaId ?? this.categoriaId,
      categoriaNombre: categoriaNombre ?? this.categoriaNombre,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      estaDisponible: estaDisponible ?? this.estaDisponible,
      stock: stock ?? this.stock,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}

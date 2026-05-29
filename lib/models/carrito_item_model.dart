class CarritoItemModel {
  final String productoId;
  final String nombre;
  final double precio;
  final int cantidad;
  final String imagenUrl;

  CarritoItemModel({
    required this.productoId,
    this.nombre = '',
    this.precio = 0.0,
    this.cantidad = 1,
    this.imagenUrl = '',
  });

  double get subtotal => precio * cantidad;

  factory CarritoItemModel.fromMap(Map<String, dynamic> map) {
    return CarritoItemModel(
      productoId: (map['productoId'] ?? '').toString(),
      nombre: (map['nombre'] ?? '').toString(),
      precio: (map['precio'] ?? 0).toDouble(),
      cantidad: (map['cantidad'] ?? 1).toInt(),
      imagenUrl: (map['imagenUrl'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productoId': productoId,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'imagenUrl': imagenUrl,
    };
  }

  CarritoItemModel copyWith({
    String? productoId,
    String? nombre,
    double? precio,
    int? cantidad,
    String? imagenUrl,
  }) {
    return CarritoItemModel(
      productoId: productoId ?? this.productoId,
      nombre: nombre ?? this.nombre,
      precio: precio ?? this.precio,
      cantidad: cantidad ?? this.cantidad,
      imagenUrl: imagenUrl ?? this.imagenUrl,
    );
  }
}

import 'carrito_item_model.dart';

class PedidoModel {
  final String id;
  final String usuarioId;
  final String usuarioNombre;
  final List<CarritoItemModel> items;
  final double total;
  final String estado;
  final String metodoPago;
  final Map<String, String> pagoDetalles;
  final DateTime fechaPedido;
  final String notas;

  PedidoModel({
    required this.id,
    this.usuarioId = '',
    this.usuarioNombre = '',
    this.items = const [],
    this.total = 0.0,
    this.estado = 'pendiente',
    this.metodoPago = '',
    this.pagoDetalles = const {},
    DateTime? fechaPedido,
    this.notas = '',
  }) : fechaPedido = fechaPedido ?? DateTime.now();

  factory PedidoModel.fromMap(Map<String, dynamic> map, String id) {
    final itemsRaw = (map['items'] as List<dynamic>?) ?? [];
    final items = itemsRaw
        .map((e) => CarritoItemModel.fromMap(e as Map<String, dynamic>))
        .toList();

    return PedidoModel(
      id: id,
      usuarioId: (map['usuarioId'] ?? '').toString(),
      usuarioNombre: (map['usuarioNombre'] ?? '').toString(),
      items: items,
      total: (map['total'] ?? 0).toDouble(),
      estado: (map['estado'] ?? 'pendiente').toString(),
      metodoPago: (map['metodoPago'] ?? '').toString(),
      pagoDetalles: Map<String, String>.from(map['pagoDetalles'] ?? {}),
      fechaPedido: (map['fechaPedido'] as dynamic)?.toDate(),
      notas: (map['notas'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usuarioId': usuarioId,
      'usuarioNombre': usuarioNombre,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'estado': estado,
      'metodoPago': metodoPago,
      'pagoDetalles': pagoDetalles,
      'fechaPedido': fechaPedido,
      'notas': notas,
    };
  }

  PedidoModel copyWith({
    String? id,
    String? usuarioId,
    String? usuarioNombre,
    List<CarritoItemModel>? items,
    double? total,
    String? estado,
    String? metodoPago,
    Map<String, String>? pagoDetalles,
    DateTime? fechaPedido,
    String? notas,
  }) {
    return PedidoModel(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      usuarioNombre: usuarioNombre ?? this.usuarioNombre,
      items: items ?? this.items,
      total: total ?? this.total,
      estado: estado ?? this.estado,
      metodoPago: metodoPago ?? this.metodoPago,
      pagoDetalles: pagoDetalles ?? this.pagoDetalles,
      fechaPedido: fechaPedido ?? this.fechaPedido,
      notas: notas ?? this.notas,
    );
  }
}

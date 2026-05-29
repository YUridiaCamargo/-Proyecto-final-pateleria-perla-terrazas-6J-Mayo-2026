import 'package:flutter/material.dart';
import '../models/carrito_item_model.dart';
import '../models/producto_model.dart';

class CarritoProvider extends ChangeNotifier {
  final List<CarritoItemModel> _items = [];

  List<CarritoItemModel> get items => List.unmodifiable(_items);
  int get totalItems => _items.fold(0, (sum, item) => sum + item.cantidad);
  double get totalPrecio =>
      _items.fold(0.0, (sum, item) => sum + item.subtotal);
  bool get estaVacio => _items.isEmpty;

  bool estaEnCarrito(String productoId) {
    return _items.any((item) => item.productoId == productoId);
  }

  void agregarItem(ProductoModel producto) {
    final index = _items.indexWhere((i) => i.productoId == producto.id);
    if (index >= 0) {
      final old = _items[index];
      _items[index] = old.copyWith(cantidad: old.cantidad + 1);
    } else {
      _items.add(
        CarritoItemModel(
          productoId: producto.id,
          nombre: producto.nombre,
          precio: producto.precio,
          cantidad: 1,
          imagenUrl: producto.imagenUrl,
        ),
      );
    }
    notifyListeners();
  }

  void quitarItem(String productoId) {
    _items.removeWhere((i) => i.productoId == productoId);
    notifyListeners();
  }

  void aumentarCantidad(String productoId) {
    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index >= 0) {
      final old = _items[index];
      _items[index] = old.copyWith(cantidad: old.cantidad + 1);
      notifyListeners();
    }
  }

  void disminuirCantidad(String productoId) {
    final index = _items.indexWhere((i) => i.productoId == productoId);
    if (index >= 0) {
      final old = _items[index];
      if (old.cantidad <= 1) {
        _items.removeAt(index);
      } else {
        _items[index] = old.copyWith(cantidad: old.cantidad - 1);
      }
      notifyListeners();
    }
  }

  void limpiarCarrito() {
    _items.clear();
    notifyListeners();
  }
}

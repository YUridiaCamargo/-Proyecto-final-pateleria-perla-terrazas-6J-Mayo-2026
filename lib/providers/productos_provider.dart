import 'package:flutter/material.dart';
import '../models/producto_model.dart';
import '../models/categoria_model.dart';
import '../services/firestore_service.dart';

class ProductosProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ProductoModel> _productos = [];
  List<CategoriaModel> _categorias = [];
  String _categoriaSeleccionada = 'todas';
  bool _cargando = false;
  bool _inicializado = false;

  List<ProductoModel> get productos => _productos;
  List<CategoriaModel> get categorias => _categorias;
  String get categoriaSeleccionada => _categoriaSeleccionada;
  bool get cargando => _cargando;

  List<ProductoModel> get productosFiltrados {
    if (_categoriaSeleccionada == 'todas') return _productos;
    return _productos
        .where((p) => p.categoriaId == _categoriaSeleccionada)
        .toList();
  }

  void inicializar() {
    if (_inicializado) return;
    _inicializado = true;
    _firestoreService
        .obtenerProductos()
        .listen((productos) {
          _productos = productos;
          notifyListeners();
        })
        .onError((_) {
          _cargando = false;
          notifyListeners();
        });
    _firestoreService
        .obtenerCategorias()
        .listen((categorias) {
          _categorias = categorias;
          notifyListeners();
        })
        .onError((_) {
          notifyListeners();
        });
  }

  void seleccionarCategoria(String id) {
    _categoriaSeleccionada = id;
    notifyListeners();
  }

  Future<void> agregarProducto(ProductoModel p) async {
    _cargando = true;
    notifyListeners();
    try {
      await _firestoreService.crearProducto(p);
    } catch (_) {
      rethrow;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> editarProducto(ProductoModel p) async {
    _cargando = true;
    notifyListeners();
    try {
      await _firestoreService.actualizarProducto(p);
    } catch (_) {
      rethrow;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> eliminarProducto(String id) async {
    try {
      await _firestoreService.eliminarProducto(id);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> agregarCategoria(CategoriaModel c) async {
    try {
      await _firestoreService.crearCategoria(c);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> editarCategoria(CategoriaModel c) async {
    try {
      await _firestoreService.actualizarCategoria(c);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> eliminarCategoria(String id) async {
    try {
      await _firestoreService.eliminarCategoria(id);
    } catch (_) {
      rethrow;
    }
  }
}

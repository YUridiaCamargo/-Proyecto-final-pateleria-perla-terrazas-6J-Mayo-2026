import 'package:flutter/material.dart';
import '../models/pedido_model.dart';
import '../models/carrito_item_model.dart';
import '../services/firestore_service.dart';

class PedidosProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<PedidoModel> _misPedidos = [];
  List<PedidoModel> _todosPedidos = [];
  bool _cargando = false;
  bool _todosInicializado = false;

  List<PedidoModel> get misPedidos => _misPedidos;
  List<PedidoModel> get todosPedidos => _todosPedidos;
  bool get cargando => _cargando;

  void cargarMisPedidos(String usuarioId) {
    _firestoreService
        .obtenerPedidosUsuario(usuarioId)
        .listen((pedidos) {
          _misPedidos = pedidos;
          notifyListeners();
        })
        .onError((_) {
          notifyListeners();
        });
  }

  void cargarTodosPedidos() {
    if (_todosInicializado) return;
    _todosInicializado = true;
    _firestoreService
        .obtenerTodosPedidos()
        .listen((pedidos) {
          _todosPedidos = pedidos;
          notifyListeners();
        })
        .onError((_) {
          _cargando = false;
          notifyListeners();
        });
  }

  Future<bool> realizarPedido(
    List<CarritoItemModel> items,
    double total,
    String metodoPago,
    Map<String, String> pagoDetalles,
    String notas,
    String usuarioId,
    String usuarioNombre,
  ) async {
    _cargando = true;
    notifyListeners();
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final pedido = PedidoModel(
        id: id,
        usuarioId: usuarioId,
        usuarioNombre: usuarioNombre,
        items: items,
        total: total,
        estado: 'pendiente',
        metodoPago: metodoPago,
        pagoDetalles: pagoDetalles,
        notas: notas,
      );
      await _firestoreService.crearPedido(pedido);
      return true;
    } catch (_) {
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> actualizarEstado(String pedidoId, String estado) async {
    try {
      await _firestoreService.actualizarEstadoPedido(pedidoId, estado);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> eliminarPedido(String id) async {
    try {
      await _firestoreService.eliminarPedido(id);
    } catch (_) {
      rethrow;
    }
  }
}

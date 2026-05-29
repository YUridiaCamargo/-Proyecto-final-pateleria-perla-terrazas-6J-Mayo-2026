import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/usuario_model.dart';
import '../models/categoria_model.dart';
import '../models/producto_model.dart';
import '../models/pedido_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== USUARIOS ====================

  Future<void> crearUsuario(UsuarioModel usuario) async {
    try {
      await _db.collection('usuarios').doc(usuario.id).set(usuario.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<UsuarioModel?> obtenerUsuario(String uid) async {
    try {
      final doc = await _db.collection('usuarios').doc(uid).get();
      if (!doc.exists) return null;
      return UsuarioModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> actualizarUsuario(UsuarioModel usuario) async {
    try {
      await _db.collection('usuarios').doc(usuario.id).update(usuario.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> eliminarUsuario(String uid) async {
    try {
      await _db.collection('usuarios').doc(uid).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<UsuarioModel>> obtenerTodosUsuarios() {
    return _db.collection('usuarios').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return UsuarioModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> cambiarRolAdmin(String uid, bool esAdmin) async {
    try {
      await _db.collection('usuarios').doc(uid).update({'esAdmin': esAdmin});
    } catch (e) {
      rethrow;
    }
  }

  // ==================== PRODUCTOS ====================

  Future<void> crearProducto(ProductoModel producto) async {
    try {
      await _db.collection('productos').doc(producto.id).set(producto.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> actualizarProducto(ProductoModel producto) async {
    try {
      await _db
          .collection('productos')
          .doc(producto.id)
          .update(producto.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> eliminarProducto(String id) async {
    try {
      await _db.collection('productos').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<ProductoModel>> obtenerProductos() {
    return _db.collection('productos').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProductoModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Stream<List<ProductoModel>> obtenerProductosPorCategoria(String categoriaId) {
    return _db
        .collection('productos')
        .where('categoriaId', isEqualTo: categoriaId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ProductoModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  // ==================== CATEGORÍAS ====================

  Future<void> crearCategoria(CategoriaModel categoria) async {
    try {
      await _db
          .collection('categorias')
          .doc(categoria.id)
          .set(categoria.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> actualizarCategoria(CategoriaModel categoria) async {
    try {
      await _db
          .collection('categorias')
          .doc(categoria.id)
          .update(categoria.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> eliminarCategoria(String id) async {
    try {
      await _db.collection('categorias').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<CategoriaModel>> obtenerCategorias() {
    return _db.collection('categorias').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoriaModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // ==================== PEDIDOS ====================

  Future<String> crearPedido(PedidoModel pedido) async {
    try {
      await _db.collection('pedidos').doc(pedido.id).set(pedido.toMap());
      return pedido.id;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> actualizarEstadoPedido(String id, String estado) async {
    try {
      await _db.collection('pedidos').doc(id).update({'estado': estado});
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<PedidoModel>> obtenerPedidosUsuario(String usuarioId) {
    return _db
        .collection('pedidos')
        .where('usuarioId', isEqualTo: usuarioId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return PedidoModel.fromMap(doc.data(), doc.id);
          }).toList();
        });
  }

  Stream<List<PedidoModel>> obtenerTodosPedidos() {
    return _db.collection('pedidos').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PedidoModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> eliminarPedido(String id) async {
    try {
      await _db.collection('pedidos').doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }
}

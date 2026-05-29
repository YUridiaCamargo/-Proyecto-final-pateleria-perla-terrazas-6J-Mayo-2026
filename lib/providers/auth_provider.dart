import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/usuario_model.dart';
import '../services/firestore_service.dart';
import 'productos_provider.dart';
import 'pedidos_provider.dart';
import 'usuarios_provider.dart';
import 'carrito_provider.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  User? _usuarioFirebase;
  UsuarioModel? _usuarioActual;
  bool _cargando = false;
  bool _inicializado = false;

  User? get usuarioFirebase => _usuarioFirebase;
  UsuarioModel? get usuarioActual => _usuarioActual;
  bool get cargando => _cargando;
  bool get esAdmin => _usuarioActual?.esAdmin ?? false;
  bool get estaAutenticado => _usuarioFirebase != null;

  void inicializar({
    ProductosProvider? productosProvider,
    PedidosProvider? pedidosProvider,
    UsuariosProvider? usuariosProvider,
    CarritoProvider? carritoProvider,
  }) {
    if (_inicializado) return;
    _inicializado = true;

    _auth
        .authStateChanges()
        .listen((user) async {
          _usuarioFirebase = user;
          if (user != null) {
            _cargando = true;
            notifyListeners();
            try {
              await cargarDatosUsuario(user.uid);
            } catch (_) {
              _usuarioActual = null;
            }
            _cargando = false;
            if (_usuarioActual?.esAdmin == true) {
              productosProvider?.inicializar();
              pedidosProvider?.cargarTodosPedidos();
              usuariosProvider?.cargarUsuarios();
            } else {
              productosProvider?.inicializar();
            }
            notifyListeners();
          } else {
            _usuarioActual = null;
            carritoProvider?.limpiarCarrito();
            notifyListeners();
          }
        })
        .onError((_) {
          _cargando = false;
          _usuarioActual = null;
          notifyListeners();
        });
  }

  Future<void> cargarDatosUsuario(String uid) async {
    _cargando = true;
    notifyListeners();
    try {
      _usuarioActual = await _firestoreService.obtenerUsuario(uid);
    } catch (_) {
      _usuarioActual = null;
    }
    _cargando = false;
    notifyListeners();
  }

  Future<String?> iniciarSesion(String email, String password) async {
    _cargando = true;
    notifyListeners();
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _usuarioFirebase = credential.user;
      await cargarDatosUsuario(credential.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapError(e);
    } catch (e) {
      return 'Error al iniciar sesión';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<String?> registrarse(
    String email,
    String password,
    String nombre,
  ) async {
    _cargando = true;
    notifyListeners();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      _usuarioFirebase = credential.user;
      final usuario = UsuarioModel(
        id: credential.user!.uid,
        nombre: nombre,
        email: email,
        esAdmin: false,
      );
      await _firestoreService.crearUsuario(usuario);
      _usuarioActual = usuario;
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapError(e);
    } catch (e) {
      return 'Error al registrarse';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
    _usuarioFirebase = null;
    _usuarioActual = null;
    notifyListeners();
  }

  String _mapError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'El correo ya está registrado';
      case 'invalid-email':
        return 'Correo inválido';
      case 'weak-password':
        return 'Contraseña demasiado débil';
      case 'user-not-found':
        return 'Usuario no encontrado';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      default:
        return 'Error: ${e.message ?? e.code}';
    }
  }
}

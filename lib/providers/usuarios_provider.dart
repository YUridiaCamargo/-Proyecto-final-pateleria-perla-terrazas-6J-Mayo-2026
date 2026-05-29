import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../services/firestore_service.dart';

class UsuariosProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<UsuarioModel> _usuarios = [];
  bool _cargando = false;
  bool _inicializado = false;

  List<UsuarioModel> get usuarios => _usuarios;
  bool get cargando => _cargando;

  void cargarUsuarios() {
    if (_inicializado) return;
    _inicializado = true;
    _firestoreService
        .obtenerTodosUsuarios()
        .listen((usuarios) {
          _usuarios = usuarios;
          notifyListeners();
        })
        .onError((_) {
          _cargando = false;
          notifyListeners();
        });
  }

  Future<void> actualizarUsuario(UsuarioModel u) async {
    _cargando = true;
    notifyListeners();
    try {
      await _firestoreService.actualizarUsuario(u);
    } catch (_) {
      rethrow;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> eliminarUsuario(String id) async {
    try {
      await _firestoreService.eliminarUsuario(id);
    } catch (_) {
      rethrow;
    }
  }

  Future<void> cambiarRolAdmin(String uid, bool esAdmin) async {
    try {
      await _firestoreService.cambiarRolAdmin(uid, esAdmin);
    } catch (_) {
      rethrow;
    }
  }
}

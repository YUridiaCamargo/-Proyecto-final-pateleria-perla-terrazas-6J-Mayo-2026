import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../../providers/usuarios_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/usuario_model.dart';
import '../../services/firestore_service.dart';

class AdminUsuariosScreen extends StatefulWidget {
  const AdminUsuariosScreen({super.key});

  @override
  State<AdminUsuariosScreen> createState() => _AdminUsuariosScreenState();
}

class _AdminUsuariosScreenState extends State<AdminUsuariosScreen> {
  final _busquedaCtrl = TextEditingController();
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsuariosProvider>().cargarUsuarios();
    });
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  List<UsuarioModel> _filtrar(List<UsuarioModel> usuarios) {
    if (_filtro.isEmpty) return usuarios;
    final q = _filtro.toLowerCase();
    return usuarios.where((u) {
      return u.nombre.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final usuariosProv = context.watch<UsuariosProvider>();
    final usuarios = _filtrar(usuariosProv.usuarios);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC97B9B),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '👥 Gestión de Usuarios',
          style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarAgregarDialog(context),
        backgroundColor: const Color(0xFFE8A0B4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(
          'Agregar Usuario',
          style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            color: const Color(0xFFC97B9B),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _busquedaCtrl,
                onChanged: (v) => setState(() => _filtro = v),
                style: GoogleFonts.nunito(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o email...',
                  hintStyle: GoogleFonts.nunito(
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          // Lista
          Expanded(
            child: usuariosProv.cargando
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE8A0B4)),
                  )
                : usuarios.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('👥', style: TextStyle(fontSize: 56)),
                        const SizedBox(height: 12),
                        Text(
                          _filtro.isNotEmpty
                              ? 'Sin resultados para "$_filtro"'
                              : 'No hay usuarios registrados',
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            color: const Color(
                              0xFF4A2C2A,
                            ).withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    itemCount: usuarios.length,
                    itemBuilder: (_, i) => _buildUsuarioCard(usuarios[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsuarioCard(UsuarioModel usuario) {
    final auth = context.read<AuthProvider>();
    final esYo = usuario.id == auth.usuarioActual?.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8A0B4), Color(0xFFC9A8E0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                (usuario.nombre.isNotEmpty ? usuario.nombre[0] : '?')
                    .toUpperCase(),
                style: GoogleFonts.nunito(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      usuario.nombre,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF4A2C2A),
                      ),
                    ),
                    if (esYo) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFE8A0B4,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Tú',
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFE8A0B4),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  usuario.email,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: const Color(0xFF4A2C2A).withValues(alpha: 0.5),
                  ),
                ),
                if (usuario.telefono.isNotEmpty)
                  Text(
                    usuario.telefono,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: const Color(0xFF4A2C2A).withValues(alpha: 0.4),
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    // Rol
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: usuario.esAdmin
                            ? const Color(0xFFFFD54F).withValues(alpha: 0.2)
                            : const Color(0xFF64B5F6).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        usuario.esAdmin ? 'Admin' : 'Cliente',
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: usuario.esAdmin
                              ? const Color(0xFFF9A825)
                              : const Color(0xFF64B5F6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Estado
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: usuario.esActivo
                            ? const Color(0xFF81C784).withValues(alpha: 0.15)
                            : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        usuario.esActivo ? 'Activo' : 'Inactivo',
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: usuario.esActivo
                              ? const Color(0xFF4CAF50)
                              : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Botones de acción
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF4A2C2A)),
            onSelected: (v) {
              if (v == 'editar') _mostrarEditarDialog(context, usuario);
              if (v == 'rol') _mostrarCambioRolDialog(context, usuario);
              if (v == 'eliminar') _mostrarEliminarDialog(context, usuario);
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'editar',
                child: Text('\u270F\uFE0F Editar'),
              ),
              if (!esYo)
                const PopupMenuItem(
                  value: 'rol',
                  child: Text('\uD83D\uDD11 Cambiar Rol'),
                ),
              if (!esYo)
                const PopupMenuItem(
                  value: 'eliminar',
                  child: Text(
                    '\uD83D\uDDD1\uFE0F Eliminar',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== DIÁLOGO EDITAR ====================

  void _mostrarEditarDialog(BuildContext context, UsuarioModel usuario) {
    final nombreCtrl = TextEditingController(text: usuario.nombre);
    final telefonoCtrl = TextEditingController(text: usuario.telefono);
    final direccionCtrl = TextEditingController(text: usuario.direccion);
    bool esAdmin = usuario.esAdmin;
    bool esActivo = usuario.esActivo;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDialogState) {
          final phone = MediaQuery.of(ctx).size.width < 600;
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            insetPadding: EdgeInsets.symmetric(
              horizontal: phone ? 8 : 40,
              vertical: phone ? 12 : 24,
            ),
            title: Text(
              '✏️ Editar Usuario',
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4A2C2A),
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _dialogInput(
                        'Nombre completo',
                        Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: telefonoCtrl,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      keyboardType: TextInputType.phone,
                      decoration: _dialogInput(
                        'Teléfono',
                        Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: direccionCtrl,
                      style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                      decoration: _dialogInput(
                        'Dirección',
                        Icons.location_on_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '¿Es Administrador?',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        Switch(
                          value: esAdmin,
                          activeTrackColor: const Color(0xFFE8A0B4),
                          onChanged: (v) => setDialogState(() => esAdmin = v),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '¿Cuenta Activa?',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: const Color(0xFF4A2C2A),
                          ),
                        ),
                        Switch(
                          value: esActivo,
                          activeTrackColor: const Color(0xFF81C784),
                          onChanged: (v) => setDialogState(() => esActivo = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Cancelar',
                  style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  final actualizado = usuario.copyWith(
                    nombre: nombreCtrl.text.trim(),
                    telefono: telefonoCtrl.text.trim(),
                    direccion: direccionCtrl.text.trim(),
                    esAdmin: esAdmin,
                    esActivo: esActivo,
                  );
                  try {
                    await context.read<UsuariosProvider>().actualizarUsuario(
                      actualizado,
                    );
                    if (!mounted) return;
                    _snack('✅ Usuario actualizado', const Color(0xFF81C784));
                  } catch (_) {
                    if (!mounted) return;
                    _snack('Error al actualizar usuario', Colors.red.shade300);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8A0B4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Guardar',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==================== DIÁLOGO CAMBIO ROL ====================

  void _mostrarCambioRolDialog(BuildContext context, UsuarioModel usuario) {
    final nuevoRol = !usuario.esAdmin;
    final label = nuevoRol ? 'Admin' : 'Cliente';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🔑 Cambiar Rol',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        content: Text(
          '¿Deseas cambiar el rol de ${usuario.nombre} a $label?',
          style: GoogleFonts.nunito(
            color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<UsuariosProvider>().cambiarRolAdmin(
                  usuario.id,
                  nuevoRol,
                );
                if (!mounted) return;
                _snack('✅ Rol cambiado a $label', const Color(0xFF81C784));
              } catch (_) {
                if (!mounted) return;
                _snack('Error al cambiar rol', Colors.red.shade300);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Confirmar',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== DIÁLOGO ELIMINAR ====================

  void _mostrarEliminarDialog(BuildContext context, UsuarioModel usuario) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '🗑️ Eliminar Usuario',
          style: GoogleFonts.playfairDisplay(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF4A2C2A),
          ),
        ),
        content: Text(
          '¿Estás segura de eliminar a ${usuario.nombre}? Esta acción no se puede deshacer.',
          style: GoogleFonts.nunito(
            color: const Color(0xFF4A2C2A).withValues(alpha: 0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context.read<UsuariosProvider>().eliminarUsuario(
                  usuario.id,
                );
                if (!mounted) return;
                _snack('✅ Usuario eliminado', const Color(0xFF81C784));
              } catch (_) {
                if (!mounted) return;
                _snack('Error al eliminar usuario', Colors.red.shade300);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Eliminar',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== DIÁLOGO AGREGAR ====================

  void _mostrarAgregarDialog(BuildContext context) {
    final nombreCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    bool esAdmin = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            '➕ Agregar Usuario',
            style: GoogleFonts.playfairDisplay(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF4A2C2A),
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                    decoration: _dialogInput(
                      'Nombre completo',
                      Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                    keyboardType: TextInputType.emailAddress,
                    decoration: _dialogInput(
                      'Correo electrónico',
                      Icons.email_outlined,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordCtrl,
                    style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                    obscureText: true,
                    decoration: _dialogInput(
                      'Contraseña temporal',
                      Icons.lock_outlined,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: telefonoCtrl,
                    style: GoogleFonts.nunito(color: const Color(0xFF4A2C2A)),
                    keyboardType: TextInputType.phone,
                    decoration: _dialogInput('Teléfono', Icons.phone_outlined),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '¿Es Administrador?',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: const Color(0xFF4A2C2A),
                        ),
                      ),
                      Switch(
                        value: esAdmin,
                        activeTrackColor: const Color(0xFFE8A0B4),
                        onChanged: (v) => setDialogState(() => esAdmin = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancelar',
                style: GoogleFonts.nunito(color: const Color(0xFFBDBDBD)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nombreCtrl.text.trim().isEmpty ||
                    emailCtrl.text.trim().isEmpty ||
                    passwordCtrl.text.isEmpty) {
                  return;
                }
                Navigator.pop(ctx);
                try {
                  final apiKey = FirebaseAuth.instance.app.options.apiKey;
                  final url = Uri.parse(
                    'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$apiKey',
                  );
                  final resp = await http.post(
                    url,
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'email': emailCtrl.text.trim(),
                      'password': passwordCtrl.text,
                      'returnSecureToken': false,
                    }),
                  );
                  final body = jsonDecode(resp.body);
                  if (resp.statusCode != 200) {
                    final errMsg =
                        body['error']?['message'] ?? 'Error desconocido';
                    if (!mounted) return;
                    _snack('Error Firebase: $errMsg', Colors.red.shade300);
                    return;
                  }
                  final uid = body['localId'] as String;

                  final nuevoUsuario = UsuarioModel(
                    id: uid,
                    nombre: nombreCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                    telefono: telefonoCtrl.text.trim(),
                    esAdmin: esAdmin,
                  );
                  await FirestoreService().crearUsuario(nuevoUsuario);

                  if (!mounted) return;
                  _snack(
                    '✅ Usuario creado exitosamente',
                    const Color(0xFF81C784),
                  );
                } catch (e) {
                  if (!mounted) return;
                  _snack(
                    'Error al crear usuario: ${e.toString()}',
                    Colors.red.shade300,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8A0B4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Crear',
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== HELPERS ====================

  InputDecoration _dialogInput(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.nunito(
        color: const Color(0xFF4A2C2A).withValues(alpha: 0.6),
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: const Color(0xFFE8A0B4), size: 20),
      filled: true,
      fillColor: const Color(0xFFFDF6F0),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE8A0B4), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  void _snack(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje, style: GoogleFonts.nunito()),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
